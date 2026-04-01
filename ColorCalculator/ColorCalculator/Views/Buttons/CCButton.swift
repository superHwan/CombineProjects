//
//  CCButton.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// 单个按钮
import SwiftUI

struct CCButton: View {
    @EnvironmentObject var vm: CCViewModel
    let text: String // 按钮上的文本
    let color: Color = .white // 文本前景色
    
    var body: some View {
        Button {
            vm.process(text)
        } label: {
            Text(text)
                .font(.system(size: 48).bold())
                .fontDesign(.monospaced)
                .foregroundStyle(vm.contrastingColor)
        }
    }
}

#Preview {
    CCButton(text: "1")
        .environmentObject(CCViewModel())
        .background(Color.blue)
}
