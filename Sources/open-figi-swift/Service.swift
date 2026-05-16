// Service.swift

import Foundation

public enum Service: Sendable {
	case mapping(tasks: [Request])
}

extension Service {

	var requestMethod: String { "POST" }

	var path: String {
		switch self {
		case .mapping: return "/mapping"
		}
	}

	private func body(for tasks: [Request]) throws -> Data {
		switch self {
		case .mapping:         return try JSONEncoder().encode(tasks)
		}
	}

	private func urlRequest(tasks: [Request], apiKey: String?) throws -> URLRequest {
		let url = URL(string: "https://api.openfigi.com/v3")!
			.appendingPathComponent(path)
		var request = URLRequest(url: url)
		request.httpMethod = requestMethod
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		if let apiKey {
			request.setValue(apiKey, forHTTPHeaderField: "X-OPENFIGI-APIKEY")
		}
		request.httpBody = try body(for: tasks)
		return request
	}

	private func urlRequests(chunkSize: Int, apiKey: String?) throws -> [URLRequest] {
		switch self {
		case .mapping(let tasks):
			return try tasks
				.chunks(of: chunkSize)
				.map { try urlRequest(tasks: Array($0), apiKey: apiKey) }
		}
	}
	
	public func perform(apiKey: String? = nil) -> AsyncThrowingStream<MappingResult, Error> {

		let chunkSize: Int = apiKey != nil ? 100 : 10
		let interval: TimeInterval = apiKey != nil ? 6   : 60
		let maxRequests: Int = 25
		
		let limiter = RateLimiter(maxRequests: maxRequests, interval: interval)

		return AsyncThrowingStream { continuation in
			Task {
				do {
					guard case .mapping(let tasks) = self else {
						continuation.finish()
						return
					}

					for chunk in tasks.chunks(of: chunkSize) {
						
						try await limiter.waitForSlot()

						let request = try urlRequest(tasks: chunk, apiKey: apiKey)

						let (data, response) = try await URLSession.shared.data(for: request)

						if let http = response as? HTTPURLResponse,
						   !(200...299).contains(http.statusCode) {
							throw OpenFIGIError.httpError(statusCode: http.statusCode, data: data)
						}

						do {
							let jobResponses = try JSONDecoder().decode([Response].self, from: data)

							for (request, jobResponse) in zip(chunk, jobResponses) {
								
								let result: Result<[Response.Payload], Error>
								
								if let error = jobResponse.error {
									result = .failure(OpenFIGIError.requestFailed(error))
								} else if let warning = jobResponse.warning {
									result = .failure(OpenFIGIError.notFound(warning))
								} else {
									result = .success(jobResponse.data!)
								}
								
								continuation.yield(MappingResult(request: request, result: result))
								
							}
						} catch let decoding as DecodingError {
							throw OpenFIGIError.decodingFailed(decoding)
						}
					}
					
					continuation.finish()
					
				} catch {
					continuation.finish(throwing: error)
				}
			}
		}
	}

	private struct EmptyBody: Encodable {}
	
}
