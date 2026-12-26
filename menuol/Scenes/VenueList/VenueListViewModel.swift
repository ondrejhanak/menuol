//
//  VenueManager.swift
//  menuol
//
//  Created by Ondrej Hanak on 18/07/2017.
//  Copyright © 2017 Ondrej Hanak. All rights reserved.
//

import Foundation
import UIKit

@Observable
@MainActor
final class VenueListViewModel {
	private let venueFetcher: VenueFetcher
	private let favoriteSlugsStorage: FavoritesStorageType
	private let onShowMenu: (Venue) -> Void
	@ObservationIgnored nonisolated(unsafe) private var foregroundTask: Task<Void, Never>?
	var searchPhrase = ""
	var showSpinner = false
	private(set) var allVenues: [Venue] = []
	private var lastFetchFailed = false

	/// A failed refresh stays silent while there are venues to show.
	var showError: Bool {
		lastFetchFailed && allVenues.isEmpty
	}

	var venues: [Venue] {
		allVenues
			.filter { searchPhrase.isEmpty || $0.name.localizedStandardContains(searchPhrase) }
			.sorted { lhs, rhs in
				let lhsIsFavorited = favoriteSlugsStorage.contains(lhs.slug)
				let rhsIsFavorited = favoriteSlugsStorage.contains(rhs.slug)
				if lhsIsFavorited == rhsIsFavorited {
					return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
				}
				return lhsIsFavorited
			}
	}

	// MARK: - Init

	init(venueFetcher: VenueFetcher, favoriteSlugsStorage: FavoritesStorageType, onShowMenu: @escaping (Venue) -> Void) {
		self.venueFetcher = venueFetcher
		self.favoriteSlugsStorage = favoriteSlugsStorage
		self.onShowMenu = onShowMenu
		foregroundTask = Task { [weak self] in
			for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
				await self?.fetchVenues()
			}
		}
	}

	deinit {
		foregroundTask?.cancel()
	}

	// MARK: - Public

	func isFavorited(_ venue: Venue) -> Bool {
		favoriteSlugsStorage.contains(venue.slug)
	}

	func showMenu(ofVenue venue: Venue) {
		onShowMenu(venue)
	}

	/// Fetches list of venues along with menu.
	func fetchVenues() async {
		showSpinner = allVenues.isEmpty
		defer {
			showSpinner = false
		}
		do {
			allVenues = try await venueFetcher.fetch()
			lastFetchFailed = false
		} catch {
			lastFetchFailed = true
		}
	}

	/// Toggles favorite state of given venue.
	func toggleFavorite(_ venue: Venue) {
		if favoriteSlugsStorage.contains(venue.slug) {
			favoriteSlugsStorage.remove(venue.slug)
		} else {
			favoriteSlugsStorage.save(venue.slug)
		}
	}
}
