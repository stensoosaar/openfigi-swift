//
//  Service.swift
//  openfigi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//

import Foundation


public enum Service: Sendable {
	case mapping(tasks: [MappingTask])
	case search(tasks: [QueryTask])
}


/// How a request reaches OpenFIGI. The default is `URLSession`; tests give their own.
public struct Transport: Sendable {

	public var send: @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

	public init(send: @escaping @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)) {
		self.send = send
	}

	public static let live = Transport { request in
		let (data, response) = try await URLSession.shared.data(for: request)
		guard let http = response as? HTTPURLResponse else {
			throw OpenFIGIError.unexpectedResponse("not an HTTP response")
		}
		return (data, http)
	}
}


extension Service {

	var path: String {
		switch self {
		case .mapping(_): return "/mapping"
		case .search(_): return "/search"
		}
	}

	// Limits from the OpenFIGI v3 documentation. Mapping: 25 requests a minute and 10 jobs per request without an API
	// key, 250 a minute and 100 jobs with one (kept here as 25 per 6 seconds, which is the same rate in smaller
	// bursts). Search: 5 requests a minute without a key, 20 with one.

	private func chunkSize(_ apiKeyIsPresent: Bool) -> Int {
		switch self {
		case .mapping:	return apiKeyIsPresent ? 100 : 10
		case .search:	return 1
		}
	}

	private func interval(_ apiKeyIsPresent: Bool) -> TimeInterval {
		switch self {
		case .mapping:	return apiKeyIsPresent ? 6 : 60
		case .search:	return 60
		}
	}

	private func maxRequests(_ apiKeyIsPresent: Bool) -> Int {
		switch self {
		case .mapping:	return 25
		case .search:	return apiKeyIsPresent ? 20 : 5
		}
	}

	/// Search stops after this many pages per query (OpenFIGI gives at most 150 pages of 100 results).
	private static let maxSearchPages = 150

	/// Asks OpenFIGI and yields one `Response` per task: for `.mapping` in the order of the tasks, for `.search` one
	/// per page of results. A task with no match yields `.failure(OpenFIGIError.notFound)`; the stream itself fails
	/// only when a whole request cannot be answered (HTTP error, undecodable answer).
	///
	/// - Parameters:
	///   - apiKey: raises the limits (100 jobs per request, 250 requests a minute for mapping).
	///   - transport: how the request is sent.
	///   - maxRetries: how often a request that was answered with HTTP 429 is repeated after waiting `Retry-After`.
	public func perform(apiKey: String? = nil, transport: Transport = .live, maxRetries: Int = 3) -> AsyncThrowingStream<Response, Error> {

		let hasKey = apiKey != nil
		let chunkSize = chunkSize(hasKey)
		let limiter = RateLimiter(maxRequests: maxRequests(hasKey), interval: interval(hasKey))
		let waitOnLimit = interval(hasKey)
		let path = self.path

		return AsyncThrowingStream { continuation in

			let work = Task {
				do {

					switch self {

					case .mapping(let tasks):
						for chunk in tasks.chunks(of: chunkSize) {
							let data = try await Self.post(path: path, body: try Self.encode(chunk), apiKey: apiKey,
														   transport: transport, limiter: limiter,
														   maxRetries: maxRetries, waitOnLimit: waitOnLimit)
							let wrappers = try Self.decode([ResponseWrapper].self, from: data)
							// the answer holds one entry per job, in the order of the jobs
							guard wrappers.count == chunk.count else {
								throw OpenFIGIError.unexpectedResponse("\(chunk.count) jobs sent, \(wrappers.count) results received")
							}
							for (task, wrapper) in zip(chunk, wrappers) {
								continuation.yield(Response(request: task, result: wrapper.result))
							}
						}

					case .search(let tasks):
						for task in tasks {
							var page = task
							var pages = 0
							while true {
								// /search takes one object, not an array
								let data = try await Self.post(path: path, body: try Self.encodeOne(page), apiKey: apiKey,
															   transport: transport, limiter: limiter,
															   maxRetries: maxRetries, waitOnLimit: waitOnLimit)
								let wrapper = try Self.decode(ResponseWrapper.self, from: data)
								continuation.yield(Response(request: task, result: wrapper.result))
								pages += 1
								// more results: ask again with the token OpenFIGI gave
								guard let next = wrapper.next, pages < Self.maxSearchPages else { break }
								page.start = next
							}
						}
					}

					continuation.finish()

				} catch {
					continuation.finish(throwing: error)
				}
			}

			// whoever stops reading stops the requests
			continuation.onTermination = { _ in work.cancel() }
		}
	}

	// MARK: Sending

	/// One request: waits for a slot, sends, and repeats after `Retry-After` on HTTP 429.
	private static func post(path: String, body: Data, apiKey: String?, transport: Transport, limiter: RateLimiter,
							 maxRetries: Int, waitOnLimit: TimeInterval) async throws -> Data {

		var request = URLRequest(url: URL(string: "https://api.openfigi.com/v3")!.appendingPathComponent(path))
		request.httpMethod = "POST"
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		if let apiKey { request.setValue(apiKey, forHTTPHeaderField: "X-OPENFIGI-APIKEY") }
		request.httpBody = body

		var retries = 0
		while true {
			try await limiter.waitForSlot()
			let (data, response) = try await transport.send(request)

			if response.statusCode == 429, retries < maxRetries {
				retries += 1
				let advised = response.value(forHTTPHeaderField: "retry-after").flatMap(Double.init)
				try await Task.sleep(for: .seconds(min(max(advised ?? waitOnLimit, 1), 300)))
				continue
			}
			guard (200...299).contains(response.statusCode) else {
				throw OpenFIGIError.httpError(statusCode: response.statusCode, data: data)
			}
			return data
		}
	}

	/// The tasks as the JSON array OpenFIGI expects: exactly the given tasks, nothing else.
	private static func encode(_ tasks: [any TaskRequest]) throws -> Data {
		do {
			return try JSONEncoder().encode(tasks.map(AnyTask.init))
		} catch let encoding as EncodingError {
			throw OpenFIGIError.encodingFailed(encoding)
		}
	}

	private static func encodeOne(_ task: any TaskRequest) throws -> Data {
		do {
			return try JSONEncoder().encode(AnyTask(task))
		} catch let encoding as EncodingError {
			throw OpenFIGIError.encodingFailed(encoding)
		}
	}

	private static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
		do {
			return try JSONDecoder().decode(type, from: data)
		} catch let decoding as DecodingError {
			throw OpenFIGIError.decodingFailed(decoding)
		}
	}
}


/// Encodes any task, so that a list of them can be written as one JSON array.
private struct AnyTask: Encodable {
	let base: any TaskRequest
	init(_ base: any TaskRequest) { self.base = base }
	func encode(to encoder: Encoder) throws { try base.encode(to: encoder) }
}
