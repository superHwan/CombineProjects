//
//  Settings.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 提供可订阅的当前设置的关键字（keywords），或将关键字导入可接受 binding 的视图
// 背景：SettingsView 为 ContentView 的子视图
// 值传递链1: Settings 的 keywords -(借助 App 绑定)-> ViewModel 的 filters，内部筛选成 stories -> ContentView 呈现 stories
// 值传递链2: SettingsView 用户操作关键字 影响 Settings 的 keywords -> 链 1
import Combine

final class Settings: ObservableObject {
    // 已有的关键字列表
    @Published var keywords: [FilterKeyword] = [] {
        // 保存关键字
        didSet {
            FilterKeywordStorage.saveKeywords(keywords)
        }
    }
    
    init() {
        // 读取关键词
        keywords = FilterKeywordStorage.loadKeywords()
    }
}
