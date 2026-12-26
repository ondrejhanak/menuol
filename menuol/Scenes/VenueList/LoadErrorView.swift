//
//  LoadErrorView.swift
//  menuol
//
//  Created by Ondrej Hanak on 26.12.2026.
//  Copyright © 2026 Ondrej Hanak. All rights reserved.
//

import SwiftUI

struct LoadErrorView: View {
	var retry: () -> Void

	var body: some View {
		ContentUnavailableView {
			Label("Menu se nepodařilo načíst", systemImage: "exclamationmark.icloud")
		} description: {
			Text("Zkontrolujte připojení k internetu nebo to zkuste později.")
		} actions: {
			Button("Zkusit znovu", action: retry)
				.buttonStyle(.borderedProminent)
		}
	}
}

#Preview {
	LoadErrorView {}
}
