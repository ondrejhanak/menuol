//
//  HTTPClientTests.swift
//  tests
//
//  Created by Ondřej Hanák on 04. 02. 2020.
//  Copyright © 2020 Ondrej Hanak. All rights reserved.
//

import Foundation
@testable import menuol
import Testing

struct HTTPClientTests {
	/// The body echoes the requested URL and has non-ASCII text, so a wrong URL or encoding shows in the result.
	@Test func success() async throws {
		let url = URL(string: "https://example.test/menu")!
		let session = MockURLProtocol.makeSession { request in
			let data = Data("Špenátová \(request.url?.absoluteString ?? "")".utf8)
			let response = HTTPURLResponse(url: URL(string: "https://example.com")!, statusCode: 200, httpVersion: nil, headerFields: nil)!
			return (response, data)
		}
		let result = try await HTTPClient(session: session).get(url: url)
		#expect(result == "Špenátová https://example.test/menu")
	}

	@Test(arguments: [404, 500])
	func errorStatus_throws(_ statusCode: Int) async {
		let session = MockURLProtocol.makeSession { _ in
			let response = HTTPURLResponse(url: URL(string: "https://example.com")!, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
			return (response, Data())
		}
		await #expect(throws: URLError(.badServerResponse)) {
			_ = try await HTTPClient(session: session).get(url: URL(string: "https://example.test/menu")!)
		}
	}

	@Test func failure() async {
		let session = MockURLProtocol.makeSession(error: NSError(domain: "test", code: 1))
		await #expect(throws: (any Error).self) {
			_ = try await HTTPClient(session: session).get(url: URL(string: "localhost")!)
		}
	}
}
