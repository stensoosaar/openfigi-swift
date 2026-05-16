//
//  Exchange.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//

public enum Exchange: Sendable {
	
	/**
	 ISO market identification code(MIC) of the desired instrument(s)
	 */
	case mic(String)
	
	/**
	 Exchange code of the desired instrument(s)
	 */
	case code(String)
}


extension Exchange: Encodable{
	
	enum CodingKeys: String, CodingKey {
		case mic = "micCode"
		case code = "exchCode"
	}

	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		switch self {
		case .mic(let isoCode):
			try container.encode(isoCode, forKey: .mic)
		case .code(let exchCode):
			try container.encode(exchCode, forKey: .code)
		}
	}
	
}
