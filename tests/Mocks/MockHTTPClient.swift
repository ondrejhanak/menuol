//
//  MockHTTPClient.swift
//  tests
//
//  Created by Ondrej Hanak on 28.03.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

import Foundation
@testable import menuol

actor MockHTTPClient: HTTPClientType {
	private var fails: Bool

	init(fails: Bool = false) {
		self.fails = fails
	}

	func setFails(_ fails: Bool) {
		self.fails = fails
	}

	func get(url: URL) async throws -> String {
		if fails {
			throw URLError(.badServerResponse)
		}
		return ""
	}
}
