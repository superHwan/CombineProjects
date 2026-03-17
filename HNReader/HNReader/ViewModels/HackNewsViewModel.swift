//
//  HackNewsViewModel.swift
//  HNReader
//
//  Created by Sanny on 2026/3/12.
//
import Combine
import Foundation

class HackNewsViewModel: ObservableObject {
    var subscriptions = Set<AnyCancellable>() // 管理订阅
    var hnApi = HackerNewsAPI()
    private var allStories: [Story] = []
    
    @Published var error: StoryError? = nil // 持有异常信息
    
    func fetchStories() {
        hnApi.stories()
            .receive(on: DispatchQueue.main) // 切回主线程
            .sink { completion in
                if case .failure(let error) = completion {
                    self.error = error
                }
            } receiveValue: { stories in
                self.allStories = stories
                self.error = nil
            }
            .store(in: &subscriptions)

    }
    
    // MARK: 筛选功能
    @Published var filters: [String] = [] // 关键词列表
    
    var stories: [Story] { // 筛选后，符合要求的对象组
        guard !filters.isEmpty else { // 情况一：无筛选条件
            return allStories
        }
        
        // 情况二：有筛选条目，则遍历[Story]时，符合任一条目则留下
        return allStories.filter { story in
            // 满足条件则返回 true并退出，遍历下一个 story
            filters.contains { keyword in
                story.title.lowercased().contains(keyword)
            }
        }
    }
    
    // MARK: init
    // 区分数据来源
    init(dataSource: DataSource) {
        switch dataSource {
        case .mock(let fileName):
            allStories = PreviewService.loadPreviewStories(filetName: fileName.rawValue)
        case .network:
            fetchStories()
        }
    }
    
    // MARK: 便捷初始化器
    // 预览初始化
    convenience init(forPreview fileName: JSONFileName = .testStories) {
        self.init(dataSource: .mock(fileName: fileName))
    }
    
    // 正式环境默认初始化
    convenience init() {
        self.init(dataSource: .network)
    }
    
    enum DataSource {
        case mock(fileName: JSONFileName) // 模拟数据
        case network // 网络数据（combine）
    }
}
