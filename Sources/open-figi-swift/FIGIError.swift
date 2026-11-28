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
	/// OpenFIGI found nothing for the task (its "warning", for example "No identifier found.").
	case notFound(String)
	/// The answer does not fit the request, for example fewer results than jobs.
	case unexpectedResponse(String)
	case badURL(URL)
    case unknown(Error)
}


