//
//  StatsCard.swift
//  providentia-ios
//
//  Created by Kelvin Chin on 25/11/2026.
//

import SwiftUI

struct StatsCard: View {
    let label: String
    let amount: Int
    var colour: Color = .clear
    
    var body: some View {
        HStack {
            Text(label)
                .font(.title2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("\(amount)")
                .font(.title3)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(colour.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

