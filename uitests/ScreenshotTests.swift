//
//  ScreenshotTests.swift
//  uitests
//
//  Created by Ondrej Hanak on 27.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

import XCTest

/// Takes the README screenshots from live data; run by `scripts/screenshots.py` on a fresh install.
@MainActor
final class ScreenshotTests: XCTestCase {
	/// Names readable for non-Czech speakers, most wanted first. Venues come and go, and not all have a menu every day.
	private let candidates = [
		"BOMBAY EXPRESS",
		"Telegraph Pulse",
		"Baseball Pub & Grill",
		"BOUNTY ROCK CAFE",
		"Café Kitchen",
	]
	private let favoriteCount = 2
	private let app = XCUIApplication()

	func testScreenshots() {
		continueAfterFailure = false
		app.launchArguments = ["-AppleLanguages", "(cs)", "-AppleLocale", "cs_CZ"]
		launch()
		addFavorites()
		// Starts again without the search, at the top of the list.
		app.terminate()
		launch()
		let hearts = app.cells.buttons.matching(identifier: "Odebrat z oblíbených")
		XCTAssertEqual(hearts.count, favoriteCount, "Favorites were not kept.")
		XCTAssert(app.cells.element(boundBy: 0).buttons["Odebrat z oblíbených"].exists, "Favorites are not first.")
		takeScreenshot("screenshot1")
		openFirstMenu()
		XCTAssert(app.maps.firstMatch.waitForExistence(timeout: 30), "The map did not load.")
		takeScreenshot("screenshot2")
	}

	private func launch() {
		app.launch()
		XCTAssert(app.cells.firstMatch.waitForExistence(timeout: 30), "The venue list did not load.")
	}

	private func addFavorites() {
		var added = 0
		for name in candidates where added < favoriteCount {
			if let row = search(name) {
				row.buttons["Přidat k oblíbeným"].tap()
				added += 1
			}
		}
		XCTAssertEqual(added, favoriteCount, "Too few of the candidate venues are on the site.")
	}

	private func openFirstMenu() {
		for name in candidates {
			guard let row = search(name) else { continue }
			row.staticTexts[name].tap()
			XCTAssert(app.navigationBars[name].waitForExistence(timeout: 10), "The menu did not open.")
			if !app.staticTexts["Restaurace nedodala aktuální údaje."].exists {
				return
			}
			app.navigationBars[name].buttons.firstMatch.tap()
			XCTAssert(app.searchFields.firstMatch.waitForExistence(timeout: 10), "The venue list did not come back.")
		}
		XCTFail("None of the candidate venues has a menu today.")
	}

	/// Returns the row of the venue, or nil when the site does not list it.
	private func search(_ name: String) -> XCUIElement? {
		let field = app.searchFields.firstMatch
		field.tap()
		let typed = field.value as? String ?? ""
		if typed != field.placeholderValue {
			field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: typed.count))
		}
		field.typeText(name)
		let row = app.cells.containing(.staticText, identifier: name).firstMatch
		return row.waitForExistence(timeout: 3) ? row : nil
	}

	private func takeScreenshot(_ name: String) {
		// Venue logos and map tiles load on their own and report nothing when done.
		Thread.sleep(forTimeInterval: 5)
		let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
		attachment.name = name
		attachment.lifetime = .keepAlways
		add(attachment)
	}
}
