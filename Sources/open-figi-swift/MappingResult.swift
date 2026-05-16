//
//  MappingResult.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 04.04.2026.
//


public struct MappingResult: Sendable {
	public let request: Request
	public let result: Result<[Response.Payload], Error>
}
