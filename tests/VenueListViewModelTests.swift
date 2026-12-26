//
//  VenueListViewModelTests.swift
//  tests
//
//  Created by Ondrej Hanak on 26.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

@testable import menuol
import Testing

@MainActor
struct VenueListViewModelTests {
	private func makeSUT(client: MockHTTPClient, venues: [Venue]) -> VenueListViewModel {
		VenueListViewModel(
			venueFetcher: VenueFetcher(httpClient: client, htmlParser: MockHTMLParser(venues: venues)),
			favoriteSlugsStorage: MockFavoritesStorage()
		) { _ in }
	}

	@Test func failedFirstFetch_showsErrorUntilNextSuccess() async {
		let client = MockHTTPClient(fails: true)
		let sut = makeSUT(client: client, venues: [])
		#expect(!sut.showError)
		await sut.fetchVenues()
		#expect(sut.showError)
		#expect(!sut.showSpinner)
		await client.setFails(false)
		await sut.fetchVenues()
		#expect(!sut.showError)
	}

	@Test func failedRefresh_keepsVenuesWithoutError() async {
		let client = MockHTTPClient()
		let sut = makeSUT(client: client, venues: [.stubFilled])
		await sut.fetchVenues()
		await client.setFails(true)
		await sut.fetchVenues()
		#expect(sut.venues == [.stubFilled])
		#expect(!sut.showError)
	}
}
