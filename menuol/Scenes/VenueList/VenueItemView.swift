//
//  VenueItemView.swift
//  menuol
//
//  Created by Ondřej Hanák on 30.07.2022.
//  Copyright © 2022 Ondrej Hanak. All rights reserved.
//

import Kingfisher
import SwiftUI

struct VenueItemView: View {
	var venue: Venue
	var isFavorited: Bool
	var favoriteCallback: (Venue) -> Void

	@Environment(\.dynamicTypeSize) private var typeSize

	var body: some View {
		HStack(spacing: 14) {
			if !typeSize.isAccessibilitySize {
				image
			}
			description
			Spacer()
			favoriteButton
		}
	}

	private var image: some View {
		KFImage(venue.imageURL)
			.placeholder {
				Color.gray.opacity(0.3)
					.overlay(
						Image(systemName: "camera")
							.foregroundStyle(.gray)
							.accessibility(hidden: true)
					)
			}
			.resizable()
			.aspectRatio(contentMode: .fit)
			.frame(width: 50, height: 50)
			.accessibilityIgnoresInvertColors()
			.accessibility(hidden: true)
	}

	private var description: some View {
		VStack(alignment: .leading, spacing: 4) {
			Text(venue.name)
				.font(.system(.body))
				.foregroundStyle(Color.primary)
			if let description = venue.menuTimeDescription {
				Text(description)
					.font(.system(.footnote))
					.foregroundStyle(Color.secondary)
			}
		}
	}

	private var favoriteButton: some View {
		Button {
			favoriteCallback(venue)
		} label: {
			let symbol = isFavorited ? "heart.fill" : "heart"
			let color = isFavorited ? Color.accent : Color.secondary
			Label(isFavorited ? .removeFavorite : .addFavorite, systemImage: symbol)
				.labelStyle(.iconOnly)
				.frame(width: 44, height: 44)
				.tint(color)
		}
		.buttonStyle(.borderless) // otherwise whole view triggers tap action
	}
}

#Preview {
	VStack {
		VenueItemView(venue: Venue.stubFilled, isFavorited: true) { _ in }
		VenueItemView(venue: Venue.stubEmpty, isFavorited: false) { _ in }
	}
	.padding()
}
