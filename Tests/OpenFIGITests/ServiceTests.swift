import Foundation
import Testing
@testable import OpenFIGI


/// A scripted OpenFIGI: records every request and answers from a list.
final class Script: @unchecked Sendable {

	struct Answer {
		var status = 200
		var headers: [String: String] = [:]
		var body: String
	}

	private let lock = NSLock()
	private var answers: [Answer]
	private(set) var requests: [URLRequest] = []

	init(_ answers: [Answer]) { self.answers = answers }

	var transport: Transport {
		Transport { request in
			let answer = self.take(request)
			let response = HTTPURLResponse(url: request.url!, statusCode: answer.status, httpVersion: nil, headerFields: answer.headers)!
			return (Data(answer.body.utf8), response)
		}
	}

	private func take(_ request: URLRequest) -> Answer {
		lock.withLock {
			requests.append(request)
			return answers.isEmpty ? Answer(body: "[]") : answers.removeFirst()
		}
	}

	/// The JSON array a request carried.
	func jobs(_ index: Int) throws -> [[String: Any]] {
		try JSONSerialization.jsonObject(with: requests[index].httpBody!) as! [[String: Any]]
	}

	func object(_ index: Int) throws -> [String: Any] {
		try JSONSerialization.jsonObject(with: requests[index].httpBody!) as! [String: Any]
	}
}

private func isin(_ n: Int) -> MappingTask {
	MappingTask(id: Identity("US\(String(format: "%010d", n))", type: .ISIN))
}

private func collect(_ stream: AsyncThrowingStream<Response, Error>) async throws -> [Response] {
	var all: [Response] = []
	for try await response in stream { all.append(response) }
	return all
}

private let apple = #"{"figi":"BBG000B9XRY4","name":"APPLE INC","ticker":"AAPL","exchCode":"US","compositeFIGI":"BBG000B9XRY4","securityType":"Common Stock","marketSector":"Equity","shareClassFIGI":"BBG001S5N8V8","securityType2":"Common Stock","securityDescription":"AAPL"}"#


@Suite("Mapping")
struct MappingTests {

	@Test("a request carries only its own chunk of tasks (10 without an API key)")
	func chunks() async throws {
		let script = Script([.init(body: "[" + String(repeating: #"{"warning":"No identifier found."},"#, count: 9) + #"{"warning":"No identifier found."}]"#),
							 .init(body: "[" + String(repeating: #"{"warning":"No identifier found."},"#, count: 9) + #"{"warning":"No identifier found."}]"#),
							 .init(body: "[" + String(repeating: #"{"warning":"No identifier found."},"#, count: 4) + #"{"warning":"No identifier found."}]"#)])
		let tasks = (1...25).map(isin)
		let responses = try await collect(Service.mapping(tasks: tasks).perform(transport: script.transport))

		#expect(responses.count == 25)
		#expect(script.requests.count == 3)
		#expect(try script.jobs(0).count == 10)
		#expect(try script.jobs(1).count == 10)
		#expect(try script.jobs(2).count == 5)
		// the second request holds tasks 11 to 20, not all of them
		#expect(try script.jobs(1).first?["idValue"] as? String == "US0000000011")
		#expect(try script.jobs(2).last?["idValue"] as? String == "US0000000025")
		#expect(try script.jobs(0).first?["idType"] as? String == "ID_ISIN")
	}

	@Test("with an API key the key is sent and chunks hold 100 tasks")
	func apiKey() async throws {
		let script = Script([.init(body: "[" + Array(repeating: #"{"warning":"x"}"#, count: 100).joined(separator: ",") + "]"),
							 .init(body: "[" + Array(repeating: #"{"warning":"x"}"#, count: 20).joined(separator: ",") + "]")])
		_ = try await collect(Service.mapping(tasks: (1...120).map(isin)).perform(apiKey: "secret", transport: script.transport))
		#expect(script.requests.count == 2)
		#expect(try script.jobs(0).count == 100)
		#expect(try script.jobs(1).count == 20)
		#expect(script.requests[0].value(forHTTPHeaderField: "X-OPENFIGI-APIKEY") == "secret")
		#expect(script.requests[0].url?.absoluteString == "https://api.openfigi.com/v3/mapping")
	}

	@Test("every answer is paired with its task, in order: data, no match, error")
	func pairing() async throws {
		let body = "[{\"data\":[\(apple)]},{\"warning\":\"No identifier found.\"},{\"error\":\"Too many results\"}]"
		let script = Script([.init(body: body)])
		let tasks = [isin(1), isin(2), isin(3)]
		let responses = try await collect(Service.mapping(tasks: tasks).perform(transport: script.transport))

		#expect(responses.count == 3)
		let first = try #require(responses[0].request as? MappingTask)
		#expect(first.id.value == "US0000000001")
		guard case .success(let payloads) = responses[0].result else { Issue.record("expected data"); return }
		#expect(payloads.first?.figi == "BBG000B9XRY4")
		#expect(payloads.first?.shareClassFIGI == "BBG001S5N8V8")
		#expect(payloads.first?.compositeFIGI == "BBG000B9XRY4")

		guard case .failure(let notFound) = responses[1].result, case OpenFIGIError.notFound(let warning) = notFound
		else { Issue.record("expected not found"); return }
		#expect(warning == "No identifier found.")
		#expect((responses[1].request as? MappingTask)?.id.value == "US0000000002")

		guard case .failure(let failed) = responses[2].result, case OpenFIGIError.requestFailed(let message) = failed
		else { Issue.record("expected an error"); return }
		#expect(message == "Too many results")
	}

	@Test("fewer results than jobs is an error, not a silent mispairing")
	func countMismatch() async {
		let script = Script([.init(body: #"[{"warning":"x"}]"#)])
		await #expect(throws: OpenFIGIError.self) {
			_ = try await collect(Service.mapping(tasks: [isin(1), isin(2)]).perform(transport: script.transport))
		}
	}

	@Test("an HTTP error ends the stream with the status and body")
	func httpError() async {
		let script = Script([.init(status: 500, body: "boom")])
		do {
			_ = try await collect(Service.mapping(tasks: [isin(1)]).perform(transport: script.transport))
			Issue.record("expected an error")
		} catch OpenFIGIError.httpError(let status, let data) {
			#expect(status == 500)
			#expect(String(data: data, encoding: .utf8) == "boom")
		} catch {
			Issue.record("unexpected error \(error)")
		}
	}

	@Test("HTTP 429 waits and asks the same request again")
	func rateLimited() async throws {
		let script = Script([.init(status: 429, headers: ["retry-after": "1"], body: "slow down"),
							 .init(body: "[{\"data\":[\(apple)]}]")])
		let started = ContinuousClock.now
		let responses = try await collect(Service.mapping(tasks: [isin(1)]).perform(transport: script.transport))
		#expect(script.requests.count == 2)
		#expect(ContinuousClock.now - started >= .milliseconds(900))
		#expect(try script.jobs(0).count == 1)
		#expect(try script.jobs(1).count == 1)
		guard case .success = responses[0].result else { Issue.record("expected data after the retry"); return }
	}

	@Test("a 429 that never ends gives up after the retries")
	func rateLimitedForever() async {
		let script = Script(Array(repeating: .init(status: 429, headers: ["retry-after": "1"], body: "no"), count: 5))
		do {
			_ = try await collect(Service.mapping(tasks: [isin(1)]).perform(transport: script.transport, maxRetries: 1))
			Issue.record("expected an error")
		} catch OpenFIGIError.httpError(let status, _) {
			#expect(status == 429)
			#expect(script.requests.count == 2)
		} catch {
			Issue.record("unexpected error \(error)")
		}
	}
}


@Suite("Search")
struct SearchTests {

	@Test("a search follows next until there is none, sending start with the token")
	func paging() async throws {
		let script = Script([.init(body: "{\"data\":[\(apple)],\"next\":\"token-1\"}"),
							 .init(body: "{\"data\":[\(apple)],\"next\":\"token-2\"}"),
							 .init(body: "{\"data\":[\(apple)]}")])
		let task = QueryTask(query: "AAPL", exchange: .mic("XNAS"))
		let responses = try await collect(Service.search(tasks: [task]).perform(transport: script.transport))

		#expect(responses.count == 3)
		#expect(script.requests.count == 3)
		#expect(script.requests[0].url?.absoluteString == "https://api.openfigi.com/v3/search")
		let first = try script.object(0)
		#expect(first["query"] as? String == "AAPL")
		#expect(first["micCode"] as? String == "XNAS")
		#expect(first["start"] == nil)
		#expect(try script.object(1)["start"] as? String == "token-1")
		#expect(try script.object(2)["start"] as? String == "token-2")
	}
}


@Suite("Parameters")
struct ParameterTests {

	private func json<T: Encodable>(_ value: T) throws -> [String: Any] {
		try JSONSerialization.jsonObject(with: JSONEncoder().encode(value)) as! [String: Any]
	}

	@Test("identity and exchange")
	func identity() throws {
		let task = MappingTask(id: Identity("US0378331005", type: .ISIN), exchange: .mic("XNAS"), currency: "USD",
							   marketSecDes: .Equity, securityType2: "Common Stock", includeUnlistedEquities: true)
		let object = try json(task)
		#expect(object["idType"] as? String == "ID_ISIN")
		#expect(object["idValue"] as? String == "US0378331005")
		#expect(object["micCode"] as? String == "XNAS")
		#expect(object["exchCode"] == nil)
		#expect(object["currency"] as? String == "USD")
		#expect(object["marketSecDes"] as? String == "Equity")
		#expect(object["securityType2"] as? String == "Common Stock")
		#expect(object["includeUnlistedEquities"] as? Bool == true)

		let byCode = try json(MappingTask(id: Identity("IBM", type: .TICKER), exchange: .code("US")))
		#expect(byCode["exchCode"] as? String == "US")
		#expect(byCode["micCode"] == nil)
	}

	@Test("unset parameters are not sent")
	func absent() throws {
		let object = try json(MappingTask(id: Identity("US0378331005", type: .ISIN)))
		#expect(Set(object.keys) == ["idType", "idValue"])
	}

	@Test("a range is written lower first, an open end as null")
	func ranges() throws {
		let closed = try json(MappingTask(id: Identity("X", type: .TICKER), strike: 100...200, coupon: 1.5...4))
		#expect(closed["strike"] as? [Double] == [100, 200])
		#expect(closed["coupon"] as? [Double] == [1.5, 4])

		let open = try json(MappingTask(id: Identity("X", type: .TICKER), strike: -Double.infinity...50, contractSize: 10...Double.infinity))
		let strike = try #require(open["strike"] as? [Any])
		#expect(strike[0] is NSNull)
		#expect(strike[1] as? Double == 50)
		let size = try #require(open["contractSize"] as? [Any])
		#expect(size[0] as? Double == 10)
		#expect(size[1] is NSNull)
	}

	@Test("a date interval is written start first, as YYYY-MM-DD")
	func dates() throws {
		let start = ISO8601DateFormatter().date(from: "2026-01-15T00:00:00Z")!
		let end = ISO8601DateFormatter().date(from: "2026-12-31T00:00:00Z")!
		let object = try json(MappingTask(id: Identity("X", type: .TICKER), expiration: DateInterval(start: start, end: end)))
		#expect(object["expiration"] as? [String] == ["2026-01-15", "2026-12-31"])
	}
}


@Suite("Payload")
struct PayloadTests {

	@Test("nulls and unknown fields are fine")
	func decoding() throws {
		let json = #"{"figi":"BBG000B9XRY4","name":null,"ticker":"AAPL","exchCode":"US","compositeFIGI":null,"securityType":null,"marketSector":"Equity","shareClassFIGI":"BBG001S5N8V8","securityType2":null,"securityDescription":null,"metadata":"Metadata N/A"}"#
		let payload = try JSONDecoder().decode(Payload.self, from: Data(json.utf8))
		#expect(payload.figi == "BBG000B9XRY4")
		#expect(payload.name == nil)
		#expect(payload.compositeFIGI == nil)
		#expect(payload.shareClassFIGI == "BBG001S5N8V8")
	}
}
