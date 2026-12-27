//
//  AppCoordinatorTests.swift
//  tests
//
//  Created by Ondrej Hanak on 27.06.2025.
//  Copyright © 2025 Ondrej Hanak. All rights reserved.
//

@testable import menuol
import SwiftUI
import Testing
import ViewInspector

@MainActor
struct AppCoordinatorTests {
	private func makeSUT(venues: [Venue]) -> AppCoordinator {
		AppCoordinator(
			venueFetcher: VenueFetcher(httpClient: MockHTTPClient(fails: false), htmlParser: MockHTMLParser(venues: venues)),
			favoritesStorage: MockFavoritesStorage(),
			geocoder: MockGeocoder(coordinates: [:])
		)
	}

	/// The exact path also guarantees that the coordinator starts with an empty one.
	@Test func tappingVenue_opensItsMenu() async throws {
		let venue = Venue.stubFilled
		let sut = makeSUT(venues: [venue])
		let view = sut.view(forRoute: .venues)
		// Hosting runs the view's own fetch task.
		ViewHosting.host(view: view)
		defer { ViewHosting.expel() }

		let row = try await waitFor { try view.inspect().find(ViewType.List.self).find(ViewType.Button.self) }
		try row.tap()
		#expect(sut.path == NavigationPath([AppRoute.menu(venue: venue)]))
	}

	@Test func menuRoute_showsGivenVenue() throws {
		let venue = Venue.stubFilled
		let view = makeSUT(venues: []).view(forRoute: .menu(venue: venue))
		_ = try view.inspect().find(MenuListView.self).find(text: venue.address)
	}
}
