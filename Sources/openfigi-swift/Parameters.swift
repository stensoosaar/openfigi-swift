//
//  Parameters.swift
//  openfigi-swift
//
//  Created by Sten Soosaar on 18.05.2026.
//



import Foundation


public struct Parameters: Sendable{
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
	public var marketSecDes: MarketSecDes?
	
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
	
	/**
	 Will find instruments whose contract strike falls in an interval.
	 At least one entry must be a Number .
	 -Note: When both are Number s, it is required that a <= b, also, [a, null] is equivalent to the interval [a, ∞)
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

	
}


extension Parameters: Encodable {

	enum CodingKeys: String, CodingKey {
		case currency
		case marketSecDes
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

		if let exchange = exchange{ try exchange.encode(to: encoder) }
		
		try container.encodeIfPresent(currency, forKey: .currency)
		try container.encodeIfPresent(marketSecDes?.rawValue, forKey: .marketSecDes)
		try container.encodeIfPresent(securityType, forKey: .securityType)
		try container.encodeIfPresent(securityType2, forKey: .securityType2)
		try container.encodeIfPresent(optionType?.rawValue, forKey: .optionType)

		try container.encodeIfPresent(includeUnlistedEquities, forKey: .includeUnlistedEquities)
		
		if let range = strike {
			let bounds = encodeNumericRange(range)
			try container.encode([bounds.lower, bounds.upper], forKey: .strike)
		}
		
		if let range = contractSize {
			let bounds = encodeNumericRange(range)
			try container.encode([bounds.lower, bounds.upper], forKey: .contractSize)
		}
		
		if let range = coupon {
			let bounds = encodeNumericRange(range)
			try container.encode([bounds.lower, bounds.upper], forKey: .coupon)
		}
		
		if let interval = expiration {
			let bounds = encodeDateInterval(interval, formatter: dateFormatter)
			try container.encode([bounds.lower, bounds.upper], forKey: .expiration)
		}

		if let interval = maturity {
			let bounds = encodeDateInterval(interval, formatter: dateFormatter)
			try container.encode([bounds.lower, bounds.upper], forKey: .maturity)
		}

		if let stateCode = stateCode {
			try container.encode(stateCode, forKey: .stateCode)
		}
	}
	
	private func encodeNumericRange(_ range: ClosedRange<Double>) -> (lower:Double?, upper: Double?) {
		// an open end is written as null: an infinite bound, or one at the end of the Double range
		let lowerBoundTest = range.lowerBound <= -Double.greatestFiniteMagnitude
		let upperBoundTest = range.upperBound >= Double.greatestFiniteMagnitude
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
