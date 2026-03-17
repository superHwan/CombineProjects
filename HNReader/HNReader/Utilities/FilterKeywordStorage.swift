//
//  FilterKeywordStorage.swift
//  HNReader
//
//  Created by Sanny on 2026/3/16.
//
// 存储 FilterKeyword 实例（Settings 的 keywords 属性值）
import Foundation

struct FilterKeywordStorage {
    /// 存储键
    private static var key = "filterKeywords"
    
    /// UserDefaults 实例（全局共享）
    private static let userDefaults = UserDefaults.standard
    
    // 存储：保存 [FilterKeywords] 到本地
    static func saveKeywords(_ keywords: [FilterKeyword]) {
        do {
            // 将 FilterKeyword 序列化为 Data
            let data = try JSONEncoder().encode(keywords)
            // Data 存入 UserDefaults
            userDefaults.set(data, forKey: key)
            // 强制同步（确保数据立即写入磁盘）
            userDefaults.synchronize()
        } catch {
            // 序列化失败
            print("关键词（Settings.keywords）保存失败：\(error.localizedDescription)")
        }
    }
    
    // 读取：本地加载 [FilterKeyword]
    static func loadKeywords() -> [FilterKeyword] {
        // 通过 key 从 UserDefaults 中取出数据
        guard let data = userDefaults.data(forKey: key) else {
            return [] // 首次使用返回 []
        }
        
        do {
            // Data 反序列化为 [FilterKeyword]
            let keywords = try JSONDecoder().decode([FilterKeyword].self, from: data)
            return keywords
        } catch {
            // 反序列化失败
            print("关键词（Settings.keywords）加载失败：\(error.localizedDescription)")
            return []
        }
    }
    
    /// 清空所有关键词
    static func clearKeywords() {
        userDefaults.removeObject(forKey: key) // 删除对应键的数据
        userDefaults.synchronize()
    }
}
