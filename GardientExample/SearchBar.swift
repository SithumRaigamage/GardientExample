//
//  SearchBar.swift
//  GardientExample
//
//  Created by Sithum Raigamage on 2025-12-20.
//

import SwiftUI

struct SearchBar: View {
    
    @Binding var text: String
    var onFind: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 5) {
            
            HStack {
                HStack {
                    Text("Change Location")
                        .font(.subheadline)
                        .foregroundColor(.black)
                        
                    TextField("Enter New Location", text: $text)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.white)        // ✅ White TextField
                        .cornerRadius(6)
                        .disableAutocorrection(true)
                    
                    Button(action: {
                        onFind?()
                    }) {
                        Image(systemName: "location.magnifyingglass")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(12)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.9))   // Fixed opacity (was 3.9)
            .cornerRadius(12)
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }
}

#Preview {
    ZStack {
        Color.blue.ignoresSafeArea() // Background to show transparency
        SearchBar(text: .constant(""))
    }
}
