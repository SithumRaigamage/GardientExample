//
//  GradientBackground.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import SwiftUI

struct AppGradients {
    static let home = [Color.blue, Color.purple, Color.pink]
    static let map = [Color.orange, Color.yellow, Color.red]
    static let forecast = [Color.mint, Color.teal, Color.blue]
    static let profile = [Color.indigo, Color.cyan, Color.blue]
}

struct GradientBackground: View {
    var colors: [Color]
    var startPoint: UnitPoint = .topLeading
    var endPoint: UnitPoint = .bottomTrailing
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: colors),
            startPoint: startPoint,
            endPoint: endPoint
        )
        .ignoresSafeArea()
    }
}

#Preview {
    GradientBackground(colors: AppGradients.home)
}
