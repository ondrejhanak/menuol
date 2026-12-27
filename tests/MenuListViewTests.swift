//
//  MenuListViewTests.swift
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
struct MenuListViewTests {
	@Test func unknownAddress_showsMapError() async throws {
		let view = MenuListView(viewModel: MenuListViewModel(venue: .stubFilled, geocoder: MockGeocoder(coordinates: [:])))
		// Hosting runs the view's own map task.
		ViewHosting.host(view: view)
		defer { ViewHosting.expel() }
		_ = try await waitFor { try view.inspect().find(text: String(localized: .mapError)) }
	}
}
