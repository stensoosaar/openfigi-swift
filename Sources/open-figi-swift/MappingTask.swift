//
//  Request.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


import Foundation



	
public struct MappingTask: TaskRequest{
		
	/**
	Type of third party identifier.
	*/
	public var id: Identity
	
	public var parameters: Parameters
		
	public init(
		id: Identity,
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
		self.id = id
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

extension MappingTask: Encodable {

	enum CodingKeys: String, CodingKey {
		case idType, idValue
	}
	
	public func encode(to encoder: Encoder) throws {
		try id.encode(to: encoder)
		try parameters.encode(to: encoder)
	}
		
}



