//
//  Text+Extensions.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// 统一 ColorValueView、ColorNameView 的 Text 控件的样式
import SwiftUI

extension Text {
    func contrastingStyle(vm: CCViewModel, width: CGFloat, height: CGFloat) -> some View {
        self
            .foregroundStyle(vm.contrastingColor)
            .font(.system(size: 50, weight: .bold, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.1) // 尽可能展示更多信息（缩小比例）
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(width: width, height: height)
    }
}
