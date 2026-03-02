//
//  EnvironmentValues+Extensions.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/25.
//
import SwiftUI

// 自定义环境键，存储视图可用宽度
private struct ViewWidthKey: EnvironmentKey {
    static var defaultValue: CGFloat = 200 // 保底值
}

// 存储视图尺寸
private struct ViewSizeKey: EnvironmentKey {
    static var defaultValue: CGSize = CGSize(width: 400, height: 200) // 保底值，新值会从ContentView 中获取
}

// 添加自定义环境键
extension EnvironmentValues {
    var viewWidth: CGFloat {
        get { self[ViewWidthKey.self] }
        set { self[ViewWidthKey.self] = newValue - 20 }
    }
    
    var viewSize: CGSize {
        get { self[ViewSizeKey.self] }
        set { self[ViewSizeKey.self] = newValue }
    }
}
