//
//  RateLimiter.swift
//  open-figi-swift
//
//  Created by Sten Soosaar on 16.05.2026.
//


import Foundation

actor RateLimiter {

	private let maxRequests: Int
	private let interval: TimeInterval
	private var timestamps: [Date] = []

	init(maxRequests: Int, interval: TimeInterval) {
		self.maxRequests = maxRequests
		self.interval = interval
	}

	func waitForSlot() async throws {
		while true {
			try Task.checkCancellation()

			let now = Date()
			let cutoff = now.addingTimeInterval(-interval)
			timestamps.removeAll { $0 < cutoff }

			if timestamps.count < maxRequests {
				timestamps.append(now)
				return
			}

			guard let oldest = timestamps.first else { return }
			let delay = oldest.addingTimeInterval(interval).timeIntervalSinceNow

			if delay > 0 {
				try await Task.sleep(for: .seconds(delay))
			}
		}
	}
}
