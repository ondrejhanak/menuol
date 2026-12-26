//
//  VenueListViewTests.swift
//  tests
//
//  Created by Ondrej Hanak on 26.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

@testable import menuol
import SwiftUI
import Testing
import ViewInspector

@MainActor
struct VenueListViewTests {
	@Test func retryAfterFailedFetch_showsVenues() async throws {
		let client = MockHTTPClient(fails: true)
		let view = VenueListView(viewModel: VenueListViewModel(
			venueFetcher: VenueFetcher(httpClient: client, htmlParser: MockHTMLParser(venues: [.stubFilled])),
			favoriteSlugsStorage: MockFavoritesStorage()
		) { _ in })
		// Hosting runs the view's own fetch task.
		ViewHosting.host(view: view)
		defer { ViewHosting.expel() }

		let retryButton = try await waitFor { try view.inspect().find(LoadErrorView.self).find(button: "Zkusit znovu") }
		await client.setFails(false)
		try retryButton.tap()
		_ = try await waitFor { try view.inspect().find(text: Venue.stubFilled.name) }
		#expect(throws: (any Error).self) { try view.inspect().find(LoadErrorView.self) }
	}

	private func waitFor<T>(_ find: () throws -> T) async throws -> T {
		for _ in 0 ..< 500 {
			if let found = try? find() {
				return found
			}
			try await Task.sleep(for: .milliseconds(10))
		}
		return try find()
	}
}
