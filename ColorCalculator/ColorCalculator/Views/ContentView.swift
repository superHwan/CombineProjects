//
//  ContentView.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/27.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: CCViewModel
    @State private var viewWidth: CGFloat = 400
    
    
    var body: some View {
        VStack {
            Spacer()
            ColorValueView(type: .hex, width: viewWidth)
            HStack {
                ColorValueView(type: .rgba, width: viewWidth/2)
                ColorNameView(width: viewWidth/2)
            }
            CCButtonRows()
        }
        .background(vm.color)
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .ignoresSafeArea()
        .onGeometryChange(for: CGSize.self) { proxy in
            proxy.frame(in: .global).size
        } action: { size in
            viewWidth = size.width
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(CCViewModel())
}
