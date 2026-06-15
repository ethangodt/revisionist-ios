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
            LinearGradient(
                colors: [Color(white: 0.08), Color(white: 0.02)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            FoilGrid()
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            NavBar()
        }
        .preferredColorScheme(.dark)
    }
}

private struct NavBar: View {
    var body: some View {
        HStack {
            Text("Revisionist")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Spacer()
            Button {
                // settings action
            } label: {
                Image(systemName: "gear")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }
}

#Preview {
    ContentView()
}
