

import Foundation


public enum Service: Sendable{
	
	/**
		Map third-party identifiers to FIGIs
	 */
	case mapping(tasks: [Request])
	
	/**
		Filter for FIGIs using keywords and optional filters
	 */
	case search
	/**
		Search for FIGIs using keywords and optional filters
	 */
	case filter
}


extension Service {
	
	var requestMethod: String {
		switch self {
		case .mapping, .search, .filter:
			return "POST"
		}
	}
	
	var path: String {
		switch self {
		case .mapping:  return "/mapping"
		case .search:   return "/search"
		case .filter:   return "/filter"
		}
	}
	
	var body: Data {
		get throws {
			let encoder = JSONEncoder()
			switch self {
			case .mapping(let tasks):
				return try encoder.encode(tasks)
			case .search, .filter:
				return try encoder.encode(EmptyBody())
			}
		}
	}

	
	func urlRequest(apiKey: String? = nil) throws -> URLRequest {
		
		let url = URL(string: "https://api.openfigi.com/v3")!.appendingPathComponent(path)
		
		var request = URLRequest(url: url)
		request.httpMethod = requestMethod
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		if let apiKey { request.setValue(apiKey, forHTTPHeaderField: "X-OPENFIGI-APIKEY")}
		request.httpBody = try body
		return request
	}
	
	
	public func perform(apiKey: String? = nil) async throws -> [Response] {
		
		let request = try urlRequest(apiKey: apiKey)

		let (data, response) = try await URLSession.shared.data(for: request)

		if let http = response as? HTTPURLResponse,
		   !(200...299).contains(http.statusCode) {
			throw OpenFIGIError.httpError(statusCode: http.statusCode, data: data)
		}
		
		do {
			return try JSONDecoder().decode([Response].self, from: data)
		} catch let decoding as DecodingError {
			throw OpenFIGIError.decodingFailed(decoding)
		}
	}
	
	private struct EmptyBody: Encodable {}
	
}
