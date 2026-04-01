//
//  Color+Extensions.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/27.
//
import SwiftUI

extension Color {
    /// 删除前缀"#"后，根据长度进行处理：有效长度时，均转为长度8；否则，返回nil
    static func standardized(hex: String) -> String? {
        var standardized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if standardized.hasPrefix("#") {
            standardized = String(standardized.dropFirst())
        }
        // 长度处理，默认长度6/8才是有效的
        if standardized.count == 8 {
            return standardized
        } else if standardized.count == 6 { // 填充"FF" 作为默认透明度
            return "FF" + standardized
        } else {
            return nil
        }
    }
    
    static func hexToRGBA(_ hex: String) -> (red: Double, green: Double, blue: Double, opacity: Double)? {
        guard let hexString = standardized(hex: hex) else { return nil }
        
        var r, g, b, o: Double
        
        // "AARRGGBB" -> 0xAARRGGBB
        let scanner = Scanner(string: hexString)
        var hexNumber: UInt64 = 0
        guard scanner.scanHexInt64(&hexNumber) else {
            return nil
        }
        
        o = CGFloat((hexNumber & 0xFF000000) >> 24) / 255
        r = CGFloat((hexNumber & 0x00FF0000) >> 16) / 255
        g = CGFloat((hexNumber & 0x0000FF00) >> 8) / 255
        b = CGFloat(hexNumber & 0x000000FF) / 255
        
        return (r, g, b, o)
    }
    
    /// 获得透明度信息
    static func opacityString(forHex hex: String) -> String {
        guard let opacity = hexToRGBA(hex)?.opacity else {
            return ""
        }
        return "\(Int(opacity * 100))%"
    }
    
    /// 获得亮度信息，用于设置字体前景色
    /// 规则：亮度 > 0.5 → 浅色背景 → 文字用黑色；亮度 ≤ 0.5 → 深色背景 → 文字用白色
    static func getBrightness(_ hex: String) -> Color {
        guard let values = hexToRGBA(hex) else { return .black }
        
        // W3C 标准亮度公式
        let brightness = values.red * 0.299 + values.green * 0.587 + values.blue * 0.114
        let whiteBrightness = 1.0
        // 最终亮度 = 颜色亮度 * alpha + 白色亮度 * (1 - alpha)
        let finalBrightness = brightness * values.opacity + whiteBrightness * (1 - values.opacity)
        return finalBrightness > 0.5 ? .black : .white
    }
    
    // MARK: - 初始化器
    init?(hex: String) {
        guard let standardizedHex = Color.standardized(hex: hex),
              let rgbaColor = Color.hexToRGBA(standardizedHex) else {
            return nil
        }
        self.init(.displayP3 , red: rgbaColor.0, green: rgbaColor.1, blue: rgbaColor.2, opacity: rgbaColor.3)
    }
    
    init(value: (Double, Double, Double, Double)) {
        self.init(.displayP3 , red: value.0, green: value.1, blue: value.2, opacity: value.3)
    }
}
