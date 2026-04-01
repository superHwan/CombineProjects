//
//  ColorValueView.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// Hex 和 RGBA 的信息

import SwiftUI

struct ColorValueView: View {
    @EnvironmentObject var vm: CCViewModel
    
    enum DisplayType {
        case hex, rgba
    }
    let type: DisplayType // 文本内容
    private var text: String {
        switch type {
        case .hex:
            return vm.hexText
        case .rgba:
            return vm.rgbaText
        }
    }
    var width: CGFloat = 400
    
    
    var body: some View {
        Text(text)
            .contrastingStyle(vm: vm, width: width, height: type == .hex ? width/3 : width/2)
            
    }
}

#Preview("width: 400") {
    ColorValueView(type: .hex, width: 400)
        .environmentObject(CCViewModel())
        .background(.blue)
}

#Preview("width: 200") {
    ColorValueView(type: .rgba, width: 200)
        .environmentObject(CCViewModel())
        .background(.blue)
}
