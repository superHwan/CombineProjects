//
//  CardLabelView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/16.
//
// Category 以标签的形式呈现

import SwiftUI

struct CardLabelView: View {
    var category: String
    
    var body: some View {
        Label(category, systemImage: "star.fill")
            .font(.footnote.bold())
            .fontDesign(.monospaced)
    }
}

#Preview {
    CardLabelView(category: "travel")
}
