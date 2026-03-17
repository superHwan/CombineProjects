//
//  Story.swift
//  HNReader
//
//  Created by Sanny on 2026/3/8.
//
// API: https://github.com/HackerNews/API?tab=readme-ov-file
// 基础字段：by, id, time, title, type, url；可选字段：score, parts、kids（数组类型）...
// 注意：comment 无 title 字段，ask 无 url 字段
import Foundation

struct Story: Codable, Identifiable {
    let id: Int
    let author: String
    let title: String
    let time: TimeInterval
    let type: String
    let url: String
    
    // 可只提供 CodingKeys
    enum CodingKeys: String, CodingKey {
        case id, author = "by", title, time, type, url
    }
    
//    init(from decoder: any Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//        self.id = try container.decode(Int.self, forKey: .id)
//        self.author = try container.decode(String.self, forKey: .author)
//        self.title = try container.decode(String.self, forKey: .title)
//        self.time = try container.decode(TimeInterval.self, forKey: .time)
//        self.type = try container.decode(String.self, forKey: .type)
//        self.url = try container.decode(String.self, forKey: .url)
//    }
//    
//    func encode(to encoder: any Encoder) throws {
//        var container = encoder.container(keyedBy: CodingKeys.self)
//        try container.encode(self.id, forKey: .id)
//        try container.encode(self.author, forKey: .author)
//        try container.encode(self.title, forKey: .title)
//        try container.encode(self.time, forKey: .time)
//        try container.encode(self.type, forKey: .type)
//        try container.encode(self.url, forKey: .url)
//    }
}

extension Story: Comparable, Hashable {
    static func < (lhs: Story, rhs: Story) -> Bool {
        return lhs.time > rhs.time
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
