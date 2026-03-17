//
//  HackerNewsAPI.swift
//  HNReader
//
//  Created by Sanny on 2026/3/10.
//
// 从 API 获取 Story / [Story] 属性，以 AnyPublisher<?, StoryError> 的形式返回以供订阅
// 可合并到 StoryService

import Foundation
import Combine

struct HackerNewsAPI {
    
    /// 后台线程
    private let apiQueue = DispatchQueue(label: "HackNewsAPI", qos: .default, attributes: .concurrent)
    
    /// API 端点
    enum EndPoint {
        case story(Int)
        case stories
        
        static let urlPrefix = URL(string: "https://hacker-news.firebaseio.com/v0/")!
        
        var url: URL {
            switch self {
            case .story(let id):
                return EndPoint.urlPrefix.appending(path: "item/\(id).json")
            case .stories:
                return EndPoint.urlPrefix.appending(path: "newstories.json")
            }
        }
    }
    
    // MARK: 通过 API 获取数据
    let decoder = JSONDecoder() // 多处使用
    let maxStories = 10 // 单次最大获取数量
    
    /// 获取单个 Story 并处理异常
    /// 后台线程执行（apiQueue），提取响应数据，解码为 Story，捕获异常并静默处理，类型擦除以统一返回类型。
    /// - Parameter id: 待获取的 Story 实例的 ID
    func story(id: Int) -> AnyPublisher<Story, StoryError> {
        URLSession.shared.dataTaskPublisher(for: EndPoint.story(id).url)
            .receive(on: apiQueue) // 切换到后台线程执行
            .map { $0.0 } // 只获取 Data
            .decode(type: Story.self, decoder: decoder)
            .catch { _ in
                Empty() // 静默处理，返回空流
            }
            .eraseToAnyPublisher() // 类型擦除
        
    }
    
    // MARK: merge(with:) 合并
    /// 合并多个 单个Story的数据流（流数量 <= 8）
    /// - Parameter storyIDs: 待形成Publisher 的 Story ID 数组
    /// - Returns: 连续输出多个 Story 的数据流
    func mergedStories(ids storyIDs: [Int]) -> AnyPublisher<Story, StoryError> {
        let storyIDs = Array(storyIDs.prefix(maxStories)) // 截取前 10 个
        precondition(!storyIDs.isEmpty) // 运行时校验，数组非空
        
        // reduce的预备工作
        let initialPublisher = story(id: storyIDs[0]) // 初始值，用作基础数据流
        let remainder = Array(storyIDs.dropFirst()) // 排除首个ID，用于遍历合并流
        
        // reduce处理：通过 merge(with:) 将 combined（已合并的数据流）与新 ID 的数据流合并
        return remainder.reduce(initialPublisher) { combinedPublisher, newId in
            let newPublisher = story(id: newId)
            return combinedPublisher.merge(with: newPublisher)
                .eraseToAnyPublisher()
        }
    }
    
    /// 根据 Story 的 ID 列表，批量请求，获得 Story 数组
    func stories() -> AnyPublisher<[Story], StoryError> {
        URLSession.shared.dataTaskPublisher(for: EndPoint.stories.url)
            .map { $0.0 }
            .decode(type: [Int].self, decoder: decoder)
            .mapError { error -> StoryError in // dataTaskPublisher、decode 可能出现的异常映射为StoryError
                switch error {
                case is URLError:
                    return StoryError.addressUnreachable(url: EndPoint.stories.url)
                default:
                    return StoryError.invalidResponse(status: nil, message: nil)
                }
            }
            .filter { !$0.isEmpty } // 过滤空数组，为空则终止
            .flatMap { storyIDs in // 转换数据流（[Int] → 多个 Story 的数据流）
                return self.mergedStories(ids: storyIDs)
            }
            .scan([]) { (stories, nextStory) -> [Story] in // 累加为数组
                return stories + [nextStory]
            }
            .map { stories in
                stories.sorted()
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: flatMap 合并
    /// 合并多个 单个Story的数据流
    func flattedStories(ids storyIDs: [Int]) -> AnyPublisher<Story, StoryError> {
        let storyIDs = Array(storyIDs.prefix(maxStories)) // 截取前 10 个
        return Publishers.Sequence(sequence: storyIDs)
            .flatMap(maxPublishers: .max(8)) { id -> AnyPublisher<Story, StoryError> in
                self.story(id: id)
            }
            .eraseToAnyPublisher()
    }
    
    func stories_flatted() -> AnyPublisher<[Story], StoryError> {
        URLSession.shared.dataTaskPublisher(for: EndPoint.stories.url)
            .map { $0.0 }
            .decode(type: [Int].self, decoder: decoder)
            .mapError { error -> StoryError in
                switch error {
                case is URLError:
                    return StoryError.addressUnreachable(url: EndPoint.stories.url)
                default:
                    return StoryError.invalidResponse(status: nil, message: nil)
                }
            }
            .filter { !$0.isEmpty }
            .flatMap { storyIDs in
                return self.flattedStories(ids: storyIDs)
            }
            .scan([]) { (stories, nextStory) -> [Story] in
                return stories + [nextStory]
            }
            .map { stories in
                stories.sorted()
            }
            .eraseToAnyPublisher()
    }
}
