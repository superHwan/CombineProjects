//
//  FilterKeyword.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 待筛选关键字的类型，用于后续存储
import Foundation
import Combine
struct FilterKeyword: Identifiable, Codable {
    var id: String { value }
    let value: String // 待筛选的关键字
}
