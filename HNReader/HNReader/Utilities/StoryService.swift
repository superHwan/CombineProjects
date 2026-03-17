//
//  StoryService.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 预览用：本地解码
import Foundation

struct StoryService {
    //MARK: 从 Bundle 解码 JSON 数据
    static func fetchStoryFromBundle(fileName: String) throws -> Story {
        guard let fileURL = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NSError(domain: "FileNotFound", code: 404, userInfo: [NSLocalizedDescriptionKey : "JSON 文件未找到"])
        }
        let jsonData = try Data(contentsOf: fileURL)
        
        let decodedData = try JSONDecoder().decode(Story.self, from: jsonData)
        return decodedData
    }
    
    static func fetchStoriesFromBundle(fileName: String) throws -> [Story] {
        guard let fileURL = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NSError(domain: "FileNotFound", code: 404, userInfo: [NSLocalizedDescriptionKey : "JSON 文件未找到"])
        }
        let jsonData = try Data(contentsOf: fileURL)
        
        let decodedData = try JSONDecoder().decode([Story].self, from: jsonData)
        return decodedData
    }
}
