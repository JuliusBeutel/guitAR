//
//  ChordCard.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import SwiftUI

struct ChordCard: View {
    let chord: String
    
    var body: some View {
        VStack {
            Text(chord)
                .font(.headline)
                .padding(.top, 8)
            
            Divider()
            
            Image(chord)
                .resizable()
                .scaledToFit()
                .padding()
        }
        .frame(width: 160, height: 200)
        .background(Color(.systemGray))
        .cornerRadius(16)
        .shadow(radius: 4)
        .padding()
    }
}
