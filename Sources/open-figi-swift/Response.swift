//
//  Response.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


public struct Response: Sendable, Codable {
	
	public struct Payload: Sendable, Codable{
		public let figi: String?
		public let name: String?
		public let ticker: String?
		public let exchCode: String?
		public let compositeFIGI: String?
		public let securityType: String?
		public let marketSector: String?
		public let shareClassFIGI: String?
		public let securityType2: String?
		public let securityDescription: String?
	}
	
	public let data: [Payload]?
	public let warning: String?  
	public let error: String?
	public let next: String?

}
