//
//  MockGeocoder.swift
//  tests
//
//  Created by Ondrej Hanak on 28.03.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

import CoreLocation
@testable import menuol

struct MockGeocoder: GeocoderType {
	let coordinates: [String: CLLocationCoordinate2D]

	func coordinate(for address: String) async throws -> CLLocationCoordinate2D {
		guard let coordinate = coordinates[address] else {
			throw CLError(.geocodeFoundNoResult)
		}
		return coordinate
	}
}
