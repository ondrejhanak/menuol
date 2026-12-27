//
//  MenuListViewModelTests.swift
//  tests
//
//  Created by Ondrej Hanak on 26.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

import CoreLocation
@testable import menuol
import Testing

@MainActor
struct MenuListViewModelTests {
	@Test func foundAddress_centersMapOnIt() async {
		let venue = Venue.stubFilled
		let coordinate = CLLocationCoordinate2D(latitude: 49.5940214, longitude: 17.2514789)
		let sut = MenuListViewModel(venue: venue, geocoder: MockGeocoder(coordinates: [venue.address: coordinate]))
		await sut.loadMapRegion()
		#expect(sut.mapRegion?.center.latitude == coordinate.latitude)
		#expect(sut.mapRegion?.center.longitude == coordinate.longitude)
	}
}
