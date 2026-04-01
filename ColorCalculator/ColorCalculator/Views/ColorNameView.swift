//
//  ColorNameView.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// 实现只完整显示一个Text：Text 与 ScrollView 的高度一致
import SwiftUI

struct ColorNameView: View {
    @EnvironmentObject var vm: CCViewModel
    var width: CGFloat = 200
    
    
    var body: some View {
        ScrollView {
            Text(vm.englishName)
                .contrastingStyle(vm: vm, width: width, height: width/2)
            Text(vm.chineseName)
                .contrastingStyle(vm: vm, width: width, height: width/2)
        }
        .frame(width: width, height: width/2) 
    }
}

#Preview {
    ColorNameView()
        .environmentObject(CCViewModel())
        .background(.blue)
}
