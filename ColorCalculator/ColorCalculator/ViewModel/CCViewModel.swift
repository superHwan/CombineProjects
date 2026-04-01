//
//  CCViewModel.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
import Combine
import SwiftUI

class CCViewModel: ObservableObject {
    @Published var hexText: String = "#ADD8E6"
    @Published var rgbaText: String = "173, 216, 230, 255"
    @Published var englishName: String = "LIGHT BLUE (100%)"
    @Published var chineseName: String = "浅蓝 (100%)"
    @Published var color: Color = Color(.displayP3, red: 173/255, green: 216/255, blue: 230/255, opacity: 1) // 背景色
    
    // 处于SFSymbol 中数字必带circle等，不使用Image(systemName:)
    let buttonTextValues: [String] =
    [AppConstants.allClear, "0" ,AppConstants.backspace] +
    (1...9).map { "\($0)" } +
    ["A", "B", "C",
     "D", "E", "F"]
    
    /// 设置字体前景色：Hex正确-白色，Hex错误-黑色
    var contrastingColor: Color {
        Color.getBrightness(hexText)
    }
    
    /// 对按钮做出反应
    func process(_ input: String) {
        switch input {
        case AppConstants.allClear:
            hexText = "#"
        case AppConstants.backspace:
            if hexText.count > 1 {
                hexText.removeLast()
            }
        case _ where hexText.count < 9:
            hexText.append(input)
        default: // 总字符数 > 9 ，或其他，不处理
            return
        }
    }
    
    /// 状态绑定，共享hexText的订阅流，建立hexText与name、color、rgbaText的自动关联，实现输入变化时的多状态同步更新
    private func configure() {
        let hexTextShared = $hexText.share()
        
        // 订阅 hexText，处理后赋值给 name
        hexTextShared
            .map {
                if let color = ColorName(hex: $0) {
                    return "\(color) \(Color.opacityString(forHex: $0))"
                }
                return "------ \(Color.opacityString(forHex: $0))"
            }
            .assign(to: &$englishName)
        hexTextShared
            .map {
                if let color = ColorName(hex: $0) {
                    return "\(color.chineseName) \(Color.opacityString(forHex: $0))"
                }
                return "------ \(Color.opacityString(forHex: $0))"
            }
            .assign(to: &$chineseName)
        
        // 订阅 hexText，处理成带RGBA值的Publisher，供多重订阅
        let colorValueShared = hexTextShared
            .map {
                Color.hexToRGBA($0)
            }
            .share()
        
        colorValueShared
            .map {
                guard let rgbaValue = $0 else {
                    return Color.white
                }
                return Color(value: rgbaValue)
            }
            .assign(to: &$color)
        
        colorValueShared
            .map {
                guard let rgbaValue = $0 else {
                    return "---, ---, ---, ---"
                }
                return [rgbaValue.red, rgbaValue.green, rgbaValue.blue, rgbaValue.opacity]
                    .map {
                        String(describing: Int($0 * 255))
                    }
                    .joined(separator: ", ")
            }
            .assign(to: &$rgbaText)
    }
    
    init() {
        configure()
    }
}
