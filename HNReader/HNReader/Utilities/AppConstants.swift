//
//  AppConstants.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
import Foundation

struct AppConstants {
    // 提供兜底值（作 “JSON解码失败 / 快速预览” 的备用方案）
    struct Data {
        static var viewStory = Story(id: 304, author: "Maxcactus", title: "Freeze 'condemned Neanderthals'", time: 1172061792, type: "story", url: "http://news.bbc.co.uk/2/hi/science/nature/6341987.stm")
        
        static var viewStory2 = Story(id: 9129199, author: "softdev12", title: "BIT Poised to Become Publicly Traded Bitcoin Fund", time: 1425249192, type: "story", url: "http://www.wsj.com/articles/bitcoin-investment-trust-gets-finras-ok-to-become-public-bitcoin-fund-1425242094")
    }
}
