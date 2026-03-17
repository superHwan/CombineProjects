//
//  PreviewService.swift
//  HNReader
//
//  Created by Sanny on 2026/3/16.
//
// 禁止实例化，功能：预览环境搭建（加载模拟数据 / 创建绑定实例）
import Foundation
import Combine

enum PreviewService {
    /// 加载模拟用数据
    static func loadPreviewStories(filetName: String, fallback: [Story] = [AppConstants.Data.viewStory]) -> [Story] {
        do {
            return try StoryService.fetchStoriesFromBundle(fileName: filetName)
        } catch {
            // 预览/调试时崩溃，正式环境返回兜底数据
            #if DEBUG
            fatalError("❌ 加载模拟数据失败：\(error.localizedDescription)")
            #else
            print("⚠️ 加载模拟数据失败，使用兜底数据：\(error.localizedDescription)")
            return fallback
            #endif
        }
    }
    
    /// 预览用：绑定关联
    static var shared: (vm: HackNewsViewModel, settings: Settings) {
        let vm = HackNewsViewModel(forPreview: .testStories)
        let settings = Settings()
        
        // 与 app 相同逻辑（Settings.keywords([FilterKeywork]) 绑定到 ViewModel.filters([String])）
        settings.$keywords
            .map { $0.map { $0.value } } // [FilterKeywork] -> [String]
            .assign(to: \.filters, on: vm)
            .store(in: &vm.subscriptions) // 订阅的生命周期要与 vm 同在（不能使用闭包内定义的属性，闭包完成即销毁，绑定失效）
        
        // 可给 keywords 设定模拟数据
//        settings.keywords = [FilterKeyword(value: "App"), FilterKeyword(value: "OS")]
        
        return (vm, settings)
    }
    
    /// 预览用：单个 Story 实例
    static var previewStory: Story {
        do {
            return try StoryService.fetchStoryFromBundle(fileName: JSONFileName.testStory304.rawValue)
        } catch {
            // 预览/调试时崩溃，正式环境返回兜底数据
            #if DEBUG
            fatalError("❌ 加载模拟数据失败：\(error.localizedDescription)")
            #else
            print("⚠️ 加载模拟数据失败，使用兜底数据：\(error.localizedDescription)")
            return AppConstants.Data.viewStory
            #endif
        }
    }
}
