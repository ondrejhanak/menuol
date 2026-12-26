//
//  VenueItemViewTests.swift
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
struct VenueItemViewTests {
	@Test(arguments: [true, false])
	func heartLabel_describesWhatTapDoes(isFavorited: Bool) throws {
		let view = VenueItemView(venue: .stubFilled, isFavorited: isFavorited) { _ in }
		let heart = try view.inspect().find(ViewType.Button.self).find(ViewType.Label.self)
		let expected = String(localized: isFavorited ? .removeFavorite : .addFavorite)
		#expect(try heart.title().text().string() == expected)
	}
}
