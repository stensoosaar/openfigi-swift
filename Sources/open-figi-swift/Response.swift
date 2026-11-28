//
//  Response.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


/// The answer to one task: the matches, or why there are none.
public struct Response: Sendable {
	/// The task this answers.
	public let request: TaskRequest
	/// The instruments found. `.failure(OpenFIGIError.notFound)` when OpenFIGI had no match (its "warning").
	public let result: Result<[Payload], Error>

	public init(request: TaskRequest, result: Result<[Payload], Error>) {
		self.request = request
		self.result = result
	}
}


/// One instrument as OpenFIGI describes it.
public struct Payload: Sendable, Codable, Hashable {
	/// The FIGI of the instrument at the level asked for (a trading venue for a listing).
	public let figi: String?
	public let name: String?
	public let ticker: String?
	public let exchCode: String?
	/// Links the venue listings of one country.
	public let compositeFIGI: String?
	public let securityType: String?
	public let marketSector: String?
	/// Links the composites of the same share class in all countries.
	public let shareClassFIGI: String?
	public let securityType2: String?
	public let securityDescription: String?
}


/// What OpenFIGI sends for one job (or for a search page): data, or a warning, or an error.
struct ResponseWrapper: Sendable, Codable {
	let data: [Payload]?
	let warning: String?
	let error: String?
	let next: String?

	/// Data wins over the others: OpenFIGI sends one of the three.
	var result: Result<[Payload], Error> {
		if let data { return .success(data) }
		if let error { return .failure(OpenFIGIError.requestFailed(error)) }
		if let warning { return .failure(OpenFIGIError.notFound(warning)) }
		return .failure(OpenFIGIError.unexpectedResponse("neither data, warning nor error"))
	}
}
