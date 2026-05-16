//
//  MapRequest.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


import Foundation

	
public struct Request: Sendable{
		
	/**
	Type of third party identifier.
	*/
	public var id: Identity
	
	/**
	 Exchange code of the desired instrument(s)
	 */
	public var exchange: Exchange?
	
	/**
	 Currency associated to the desired instrument(s)
	 */
	public var currency: String?
	
	/**
	 Market sector description of the desired instrument(s).
	 */
	public var marketSecDef: MarketSecDef?
	
	/**
	 Security type of the desired instrument(s)
	 */
	public var securityType: String?
	
	/**
	 An alternative security type of the desired instrument(s). securityType2 is typically less specific than securityType.
	 Use Market sector description if securityType2 is not available.
	 */
	public var securityType2: String?
	
	public var includeUnlistedEquities: Bool?
	
	public var optionType: OptionType?
	
	/**	Will find instruments whose contract size falls in an interval.
	 At least one entry must be a Number .
		When both are Number s, it is required that a <= b, also, [a, null] is equivalent to the interval [a, ∞)
	 */
	public var strike: ClosedRange<Double>?
	
	/**
	 Will find instruments whose contract size falls in an interval.
	 Value should be an Array interval of the form [a, b] where a , b are Numbers or null .
	 At least one entry must be a Number . When both are Number s, it is required that a <= b
	 */
	public var contractSize: ClosedRange<Double>?
	
	/**
	 Will find instruments whose coupon falls in an interval.
	 Value should be an Array interval of the form [a, b] where a , b are Numbers or null
	 */
	public var coupon: ClosedRange<Double>?
	
	/**
	 Will find instruments whose expiration date falls in an interval.
	 Value should be an Array interval of the form [a, b] where a , b are date String s or null . D
	 ate strings must be of the form YYYY-MM-DD At least one entry must be a date String .
	 */
	public var expiration: DateInterval?
	
	/**
	 Will find instruments whose maturity date falls in an interval.
	 Value should be an Array interval of the form [a, b] where a , b are date String s or null .
	 Date strings must be of the form YYYY-MM-DD At least one entry must be a date String
	 */
	public var maturity: DateInterval?
	
	/**State code of the desired instrument(s).*/
	public var stateCode: String?
	
	
	public init(
		id: Identity,
		exchange: Exchange? = nil,
		currency: String? = nil,
		marketSecDef: MarketSecDef? = nil,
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
		self.exchange = exchange
		self.currency = currency
		self.marketSecDef = marketSecDef
		self.securityType = securityType
		self.securityType2 = securityType2
		self.includeUnlistedEquities = includeUnlistedEquities
		self.optionType = optionType
		self.strike = strike
		self.contractSize = contractSize
		self.coupon = coupon
		self.expiration = expiration
		self.maturity = maturity
		self.stateCode = stateCode
	}
		
}



extension Request: Encodable {

	enum CodingKeys: String, CodingKey {
		case idType, idValue
		case exchCode, micCode, currency
		case marketSecDef
		case securityType, securityType2
		case includeUnlistedEquities
		case optionType
		case strike, contractSize, coupon, expiration, maturity
		case stateCode
	}

	var dateFormatter: ISO8601DateFormatter {
		let fmt = ISO8601DateFormatter()
		fmt.formatOptions = [.withFullDate, .withDashSeparatorInDate]
		return fmt
	}
	
	public func encode(to encoder: Encoder) throws {
		
		var container = encoder.container(keyedBy: CodingKeys.self)

		try id.encode(to: encoder)
		if let exchange = exchange{ try exchange.encode(to: encoder) }
		
		try container.encodeIfPresent(currency, forKey: .currency)
		try container.encodeIfPresent(marketSecDef?.rawValue, forKey: .marketSecDef)
		try container.encodeIfPresent(securityType, forKey: .securityType)
		try container.encodeIfPresent(securityType2, forKey: .securityType2)
		try container.encodeIfPresent(optionType?.rawValue, forKey: .optionType)

		if let includeUnlistedEquities = includeUnlistedEquities {
			try container.encodeIfPresent(includeUnlistedEquities, forKey: .includeUnlistedEquities)
		}
		
		if let range = strike {
			let (upper, lower) = encodeNumericRange(range)
			try container.encode([lower, upper], forKey: .strike)
		}
		
		if let range = contractSize {
			let (upper, lower) = encodeNumericRange(range)
			try container.encode([lower, upper], forKey: .contractSize)
		}
		
		if let range = coupon {
			let (upper, lower) = encodeNumericRange(range)
			try container.encode([lower, upper], forKey: .coupon)
		}
		
		if let interval = expiration {
			let (upper, lower) = encodeDateInterval(interval, formatter: dateFormatter)
			try container.encode([lower, upper], forKey: .expiration)
		}

		if let interval = maturity {
			let (upper, lower) = encodeDateInterval(interval, formatter: dateFormatter)
			try container.encode([lower, upper], forKey: .maturity)
		}

		if let stateCode = stateCode {
			try container.encode(stateCode, forKey: .stateCode)
		}
	}
	
	private func encodeNumericRange(_ range: ClosedRange<Double>) -> (lower:Double?, upper: Double?) {
		let lowerBoundTest = (range.lowerBound <= -Double.greatestFiniteMagnitude || range.lowerBound.isInfinite)
		let upperBoundTest =  (range.upperBound >= Double.greatestFiniteMagnitude || range.upperBound.isInfinite)
		let lower: Double? = lowerBoundTest ? nil : range.lowerBound
		let upper: Double? = upperBoundTest ? nil : range.upperBound
		return (lower, upper)
	}
	
	private func encodeDateInterval(_ range: DateInterval, formatter: ISO8601DateFormatter) -> (lower: String?, upper: String?) {
		let lower: String? = (range.start == .distantPast) ? nil : formatter.string(from: range.start)
		let upper: String? = (range.end == .distantFuture) ? nil : formatter.string(from: range.end)
		return (lower, upper)
	}
	
}
