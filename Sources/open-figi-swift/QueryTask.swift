//
//  QueryTask.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 02.09.2026.
//

import Foundation


public struct QueryTask: TaskRequest, Sendable{
	
	public var query: String
	
	public var parameters: Parameters
	
	/// The `next` token of the previous page; nil for the first one. `Service.perform` sets it while it pages.
	public var start: String?
	
	public init(
		query: String,
		exchange: Exchange? = nil,
		currency: String? = nil,
		marketSecDes: MarketSecDes? = nil,
		securityType: String? = nil,
		securityType2: String? = nil,
		includeUnlistedEquities: Bool? = nil,
		optionType: OptionType? = nil,
		strike: ClosedRange<Double>? = nil,
		contractSize: ClosedRange<Double>? = nil,
		coupon: ClosedRange<Double>? = nil,
		expiration: DateInterval? = nil,
		maturity: DateInterval? = nil,
		stateCode: String? = nil
	) {
		self.query = query
		self.parameters = Parameters()
		self.parameters.exchange = exchange
		self.parameters.currency = currency
		self.parameters.marketSecDes = marketSecDes
		self.parameters.securityType = securityType
		self.parameters.securityType2 = securityType2
		self.parameters.includeUnlistedEquities = includeUnlistedEquities
		self.parameters.optionType = optionType
		self.parameters.strike = strike
		self.parameters.contractSize = contractSize
		self.parameters.coupon = coupon
		self.parameters.expiration = expiration
		self.parameters.maturity = maturity
		self.parameters.stateCode = stateCode
	}
}




extension QueryTask: Encodable {

	enum CodingKeys: String, CodingKey {
		case query, start
	}
	
	public func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(query, forKey: .query)
		try container.encodeIfPresent(start, forKey: .start)
		try parameters.encode(to: encoder)
	}
		
}
