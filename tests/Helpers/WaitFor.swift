//
//  WaitFor.swift
//  tests
//
//  Created by Ondrej Hanak on 26.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

/// Repeats `find` until it succeeds; after about 5 seconds rethrows its error.
@MainActor
func waitFor<T>(_ find: () throws -> T) async throws -> T {
	for _ in 0 ..< 500 {
		if let found = try? find() {
			return found
		}
		try await Task.sleep(for: .milliseconds(10))
	}
	return try find()
}
