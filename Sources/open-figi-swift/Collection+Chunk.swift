//
//  Collection+Chunk.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 16.05.2026.
//


extension Collection {
	
	func chunks(of size: Int) -> [[Element]] {
		var chunks: [[Element]] = []
		var index = startIndex
		while index < endIndex {
			let end = self.index(index, offsetBy: size, limitedBy: endIndex) ?? endIndex
			chunks.append(Array(self[index..<end]))
			index = end
		}
		return chunks
	}
	
}
