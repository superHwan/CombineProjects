//
//  ScreenSize.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/27.
//
// 替代 UIScreen.main.bounds 获取屏幕尺寸
import UIKit

enum ScreenSize {
    // 默认兜底尺寸
    private static let defaultBounds: CGRect = CGRect(x: 0, y: 0, width: 393, height: 852)
    
    // 获取当前活跃窗口的 UIWindowScene
    private static var currentWindowScene: UIWindowScene? {
        
        // 获取所有已连接的场景
        UIApplication.shared.connectedScenes
            .compactMap { // 过滤出 UIWindowScene 类型
                $0 as? UIWindowScene
            }
            .first { // 筛选出活跃的窗口场景（前台运行、可见）
                $0.activationState == .foregroundActive
            }
    }
    
    // 获取当前窗口所在屏幕的物理尺寸（代替 UIScreen.main.bounds）
    static var screenBounds: CGRect {
        // 取当前窗口场景的屏幕尺寸；无活跃场景时，返回通用默认尺寸（而非 UIScreen.main）
        currentWindowScene?.screen.bounds ?? defaultBounds
    }
    
    // 获取当前窗口的实际可用尺寸（核心，替代屏幕尺寸）
    static var windownBounds: CGRect {
        guard let windownScene = currentWindowScene,
              let keyWindow = windownScene.windows.first(where: {
                  $0.isKeyWindow
              }) else {
            return defaultBounds
        }
        return keyWindow.bounds
    }
    
    /// 当前窗口的宽度
    static var windowWidth: CGFloat {
        windownBounds.width
    }
    
    /// 当前窗口的高度
    static var windowHeight: CGFloat {
        windownBounds.height
    }
    
    /// 当前窗口的安全区 Insets
    static var safeAreaInsets: UIEdgeInsets {
        guard let windowScene = currentWindowScene,
              let keyWindow = windowScene.windows.first(where: {
                  $0.isKeyWindow
              }) else {
            return .zero
        }
        return keyWindow.safeAreaInsets
    }
    
    // 可选：根据设备类型动态调整兜底尺寸（更精准）
    private static var dynamicDefaultBounds: CGRect {
        let idiom = UIDevice.current.userInterfaceIdiom
        switch idiom {
        case .phone:
            // iPhone 通用尺寸（可按机型细分）
            return UIDevice.current.model.contains("Pro") ? CGRect(x: 0, y: 0, width: 393, height: 852) : CGRect(x: 0, y: 0, width: 375, height: 812)
        case .pad:
            // iPad 通用尺寸
            return CGRect(x: 0, y: 0, width: 1024, height: 1366)
        default:
            return CGRect(x: 0, y: 0, width: 393, height: 852)
        }
    }
}
