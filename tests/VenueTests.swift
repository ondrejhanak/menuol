//
//  VenueTests.swift
//  tests
//

@testable import menuol
import Testing

struct VenueTests {
	@Test func equalityAndHashUseSlugsOnly() {
		let a = Venue(slug: "same", name: "Original", address: "", note: "")
		let b = Venue(slug: "same", name: "Different Name", address: "Different Address", note: "Different Note")
		#expect(a == b)
		#expect(a.hashValue == b.hashValue)
	}

	@Test func differentSlugs_areNotEqual() {
		let a = Venue(slug: "a", name: "Same", address: "", note: "")
		let b = Venue(slug: "b", name: "Same", address: "", note: "")
		#expect(a != b)
	}
}
