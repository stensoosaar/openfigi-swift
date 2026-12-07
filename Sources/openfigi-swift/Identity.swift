//
//  IDType.swift
//  openfigi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


public enum IDType: String, Sendable, Codable {
	
	/**
	 ISIN
	 - International Securities Identification Number.
	 Example: [{"idType":"ID_ISIN","idValue":"XX1234567890"}]
	 */
	case ISIN = "ID_ISIN"
	
	/**
	 Unique Bloomberg Identifier
	 - A legacy, internal Bloomberg identifier.
	 Example: [{"idType":"ID_BB_UNIQUE","idValue":"EQ0010080100001000"}]
	 */
	case BB_UNIQUE = "ID_BB_UNIQUE"
	
	/**
	 Sedol Number
	 - Stock Exchange Daily Official List.
	 Example: [{"idType":"ID_SEDOL","idValue":"1234567"}]
	 */
	case SEDOL = "ID_SEDOL"
	
	/**
	 Common Code
	 - A nine digit identification number.
	 Example: [{"idType":"ID_COMMON","idValue":"123456789"}]
	 */
	case COMMON = "ID_COMMON"
	
	/**
	 Wertpapierkennnummer/WKN
	 - German securities identification code.
	 Example: [{"idType":"ID_WERTPAPIER","idValue":"123456"}]
	 */
	case WERTPAPIER = "ID_WERTPAPIER"
	
	/**
	 CUSIP
	 - Committee on Uniform Securities Identification Procedures.
	 Example: [{"idType":"ID_CUSIP","idValue":"123456789"}]
	 */
	case CUSIP = "ID_CUSIP"
	
	/**
	 CINS
	 - CUSIP International Numbering System.
	 Example: [{"idType":"ID_CINS","idValue":"A12345678"}]
	 */
	case CINS = "ID_CINS"
	
	/**
	 A legacy Bloomberg identifier.
	 Example: [{"idType":"ID_BB","idValue":"123456789"}]
	 */
	case BB = "ID_BB"
	
	/**
	 A legacy Bloomberg identifier (8 characters only).
	 Example: [{"idType":"ID_BB_8_CHR","idValue":"12345678"}]
	 */
	case BB_8_CHR = "ID_BB_8_CHR"
	
	/**
	 Trace eligible bond identifier issued by FINRA.
	 Example: [{"idType":"ID_TRACE","idValue":"12345678"}]
	 */
	case TRACE = "ID_TRACE"
	
	/**
	 Italian Identifier Number
	 - The Italian Identification number consisting of five or six digits.
	 Example: [{"idType":"ID_ITALY","idValue":"123456"}]
	 */
	case ITALY = "ID_ITALY"
	
	/**
	 Common Code - A nine digit identification number.
	 Example: [{"idType":"ID_EXCH_SYMBOL","idValue":"IBM123"}]
	 */
	case EXCH_SYMBOL = "ID_EXCH_SYMBOL"
	
	/**
	 Full Exchange Symbol
	 - Contains the exchange symbol for futures, options, indices inclusive of base symbol and other security elements.
	 Example: [{"idType":"ID_FULL_EXCHANGE_SYMBOL", "idValue":"ABC 123456789"}]
	 */
	case FULL_EXCHANGE_SYMBOL = "ID_FULL_EXCHANGE_SYMBOL"
	
	/**
	 Composite Financial Instrument Global Identifier
	 - The Composite Financial Instrument Global Identifier (FIGI) enables users to link multiple FIGIs at the trading venue level within the same country or market in order to obtain an aggregated view for an instrument within that country or market.
	 Example: [{"idType":"COMPOSITE_ID_BB_GLOBAL", "idValue":"BBG000BLNNH6"}]
	 */
	case COMPOSITE_BB_GLOBAL = "COMPOSITE_ID_BB_GLOBAL"
	
	/**
	 Share Class Financial Instrument Global Identifier
	 - A Share Class level Financial Instrument Global Identifier is assigned to an instrument that is traded in more than one country. This enables users to link multiple Composite FIGIs for the same instrument in order to obtain an aggregated view for that instrument across all countries (globally).
	 Example:
	 [{"idType":"ID_BB_GLOBAL_SHARE_CLASS_LEVEL", "idValue":"BBG001S5S399"}]
	 */
	case BB_GLOBAL_SHARE_CLASS_LEVEL = "ID_BB_GLOBAL_SHARE_CLASS_LEVEL"
	
	/**
	 Financial Instrument Global Identifier (FIGI)
	 - An identifier that is assigned to instruments of all asset classes and is unique to an individual instrument. Once issued, the FIGI assigned to an instrument will not change.
	 Example:
	 [{"idType":"ID_BB_GLOBAL", "idValue":"BBG0000362Y4"}]
	 */
	case BB_GLOBAL = "ID_BB_GLOBAL"
	
	/**
	 Security ID Number Description
	 - Descriptor for a financial instrument. Similar to the ticker field, but will provide additional metadata data.
	 Example: [{"idType":"ID_BB_SEC_NUM_DES", "idValue":"IBM 7 10/30/25"}]
	 */
	case BB_SEC_NUM_DES = "ID_BB_SEC_NUM_DES"
	
	/**
	 Ticker - Ticker is a specific identifier for a financial instrument that reflects common usage.
	 Example: [{"idType":"TICKER", "idValue":"IBM"}]
	 */
	case TICKER = "TICKER"
	
	/**
	 An indistinct identifier which may be linked to multiple instruments. May need to be combined with other values to identify a unique instrument.
	 Example: [{"idType":"BASE_TICKER","idValue":"IBM"}]
	 */
	case BASE_TICKER = "BASE_TICKER"
	
	/**
	 CUSIP (8 Characters Only)
	 - Committee on Uniform Securities Identification Procedures.
	 Example: [{"idType":"ID_CUSIP_8_CHR","idValue":"12345678"}]
	 */
	case CUSIP_8_CHR = "ID_CUSIP_8_CHR"
	
	/**
	 OCC Symbol
	 - A twenty-one character option symbol standardized by the Options Clearing Corporation (OCC) to identify a U.S. option.
	 Example: [{"idType":"OCC_SYMBOL","idValue":"ABC 123456789123456789"}]
	 */
	case OCC_SYMBOL = "OCC_SYMBOL"
	
	/**
	 Unique Identifier for Future Option
	 - Bloomberg unique ticker with logic for index, currency, single stock futures, commodities and commodity options.
	 Example: [{"idType":"UNIQUE_ID_FUT_OPT","idValue":"ABCD=A1 Equity"}]
	 */
	case UNIQUE_FUT_OPT = "UNIQUE_ID_FUT_OPT"
	
	/**
	 OPRA Symbol - Option symbol standardized by the Options Price Reporting Authority (OPRA) to identify a U.S. option.
	 Example: [{"idType":"OPRA_SYMBOL","idValue":"ABC A123A456789"}]
	 */
	case OPRA_SYMBOL = "OPRA_SYMBOL"
	
	/**
	 Trading System Identifier - Unique identifier for the instrument as used on the source trading system.
	 Example: [{"idType":"TRADING_SYSTEM_IDENTIFIER","idValue":"FZH18 IBMG"}]
	 */
	case TRADING_SYSTEM_IDENTIFIER = "TRADING_SYSTEM_IDENTIFIER"
	
	/**
	 An exchange venue specific code to identify fixed income instruments primarily traded in Asia.
	 Example: [{"idType":"ID_SHORT_CODE","idValue":"123456.AB"}]
	 */
	case SHORT_CODE = "ID_SHORT_CODE"
	
	/**
	 Index code assigned by the index provider for the purpose of identifying the security.
	 Example: [{"idType":"VENDOR_INDEX_CODE","idValue":"123456"}]
	 */
	case VENDOR_INDEX_CODE = "VENDOR_INDEX_CODE"
	
}

public struct Identity: Sendable {
	public let type: IDType
	public let value: String
	
	public init(_ value: String, type: IDType, ) {
		self.type = type
		self.value = value
	}
}

extension Identity: Codable{

	enum CodingKeys: String, CodingKey {
		case type = "idType"
		case value = "idValue"
	}
	
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.type, forKey: .type)
		try container.encode(self.value, forKey: .value)
	}
	
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.type = try container.decode(IDType.self, forKey: .type)
		self.value = try container.decode(String.self, forKey: .value)
	}
	
}
