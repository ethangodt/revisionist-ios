//
//  ContentView.swift
//  Revisionist
//
//  Created by Ethan Godt on 6/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            // Dark backdrop so the holographic sheen pops.
            LinearGradient(
                colors: [Color(white: 0.08), Color(white: 0.02)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            FoilGrid()
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
