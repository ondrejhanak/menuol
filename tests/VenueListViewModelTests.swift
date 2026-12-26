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

	private func makeVenues(_ names: String...) -> [Venue] {
		names.map { Venue(slug: $0, name: $0, address: "", note: "") }
	}

	@Test func venues_areSortedIgnoringCaseAndDiacritics() async {
		let sut = makeSUT(client: MockHTTPClient(fails: false), venues: makeVenues("Zdravá pecka", "Čínská YI restaurace", "asado grill", "BISTRO TERNO"))
		await sut.fetchVenues()
		#expect(sut.venues.map(\.name) == ["asado grill", "BISTRO TERNO", "Čínská YI restaurace", "Zdravá pecka"])
	}

	@Test func favorites_comeFirstUntilToggledOff() async {
		let venues = makeVenues("Zdravá pecka", "Telegraph Pulse", "asado grill")
		let sut = makeSUT(client: MockHTTPClient(fails: false), venues: venues)
		await sut.fetchVenues()
		sut.toggleFavorite(venues[0])
		sut.toggleFavorite(venues[1])
		#expect(sut.venues.map(\.name) == ["Telegraph Pulse", "Zdravá pecka", "asado grill"])
		#expect(sut.venues.map(sut.isFavorited) == [true, true, false])
		sut.toggleFavorite(venues[1])
		#expect(sut.venues.map(\.name) == ["Zdravá pecka", "asado grill", "Telegraph Pulse"])
	}

	@Test func search_ignoresCaseAndDiacritics() async {
		let sut = makeSUT(client: MockHTTPClient(fails: false), venues: makeVenues("Čínská YI restaurace", "U Berňáku"))
		await sut.fetchVenues()
		sut.searchPhrase = "cinska"
		#expect(sut.venues.map(\.name) == ["Čínská YI restaurace"])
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
		let client = MockHTTPClient(fails: false)
		let sut = makeSUT(client: client, venues: [.stubFilled])
		await sut.fetchVenues()
		await client.setFails(true)
		await sut.fetchVenues()
		#expect(sut.venues == [.stubFilled])
		#expect(!sut.showError)
	}
}
