//
//  OpenFIGIError.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//

import Foundation

public enum OpenFIGIError: Error {
    case httpError(statusCode: Int, data: Data)
	case decodingFailed(DecodingError)
	case encodingFailed(EncodingError)
    case requestFailed(String)
	case notFound(String)
	case badURL(URL)
    case unknown(Error)
}


