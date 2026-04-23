//
//  CNJViewModel.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/6.
//
// 三方面：获取Joke，Category的设定，手势反应
import Combine
import Foundation
import SwiftUI

class CNJViewModel: ObservableObject {
    var cnjAPI = ChuckNorrisJokesAPI()
    private var fetchJokeSubscription: AnyCancellable? = nil
    
    @Published var jokeError: JokeError? // 持有异常信息
    @Published var joke: Joke = AppConstants.Data.viewTravelJoke // 持有Joke
    // MARK: Category
    // 用户选择的 Category（true-勾选）
    @Published var tempSelectedCategories: [Category : Bool] = [:] // 临时状态，视图用
    @Published var finalSelectedCategories: [Category] = [] // 最终状态（筛选，使用，存储用）
    var categoriesString: String? = nil // API 的 url 处使用
    
    @Published var background = Color("Gray")
    
    // 拖拽结束的三种状态
    nonisolated enum EndState {
        case disliked, undecided, liked
    }
    @Published var endState: EndState = .undecided
    
    init() {
        // 初始化 tempSelectedCategories 为 false
        Category.allCases.forEach {
            tempSelectedCategories[$0] = false
        }
    }
    
    // 根据用户对 Category 的选择，进行获取
    func fetchJoke() {
        fetchJokeSubscription?.cancel() // 先取消订阅，防重叠
        
        fetchJokeSubscription =
        cnjAPI.joke(categoriesString)
            .receive(on: DispatchQueue.main) // 订阅时，切回主线程
            .sink { completion in
                if case .failure(let error) = completion {
                    self.jokeError = error
                }
            } receiveValue: { joke in
                self.joke = joke
                self.jokeError = nil
            }
    }
    
    // MARK: - SwiftUI Category
    /// 清空已选的Category
    func clearAllSelected() {
        tempSelectedCategories.keys.forEach {
            tempSelectedCategories[$0] = false
        }
        confirmSelected() // 注销这句 = 清空未按Confirm按钮前，临时选择的
    }
    
    /// 确认选择的Category
    func confirmSelected() {
        // true-勾选，false-无勾选
        finalSelectedCategories = tempSelectedCategories.compactMap({ (key: Category, value: Bool) in
            value ? key : nil
        })
        
        categoriesString = finalSelectedCategories.isEmpty
        ? nil
        : finalSelectedCategories.map { $0.rawValue }.joined(separator: ",")
    }
    
    // MARK: SwiftUI Gesture
    func updateCardBackground(_ dragTranslationRatio: Double) {
        switch dragTranslationRatio {
        case ...(-0.5):
            background = Color("Red")
        case 0.5...:
            background = Color("Green")
        default:
            background = Color("Gray")
        }
    }
    // 手势结束时，卡片状态
    func updateEndState(_ dragTranslationRatio: Double) {
        switch dragTranslationRatio {
        case ...(-0.5):
            endState = .disliked
        case 0.5...:
            endState = .liked
        default:
            endState = .undecided
        }
    }
    
    func resetBackground() {
        self.background = Color("Gray")
    }
}
/*
 思路二 - Combine 监听，适用于多处修改/修改节点不明确：数据源变化时，categoriesString 只计算一次
 var categoriesString: String? = nil
 init() {
     ...
     
     $finalSelectedCategories
         .sink { [weak self] categories in
             guard let self = self else { return }
             self.categoriesString = categories.isEmpty ? nil : categories.map { $0.rawValue }.joined(separator: ",")
         }
         .store(in: &subscriptions)
 }
 
 思路三：计算变量：使用，因为 Category.allCases 数量较少
 var categoriesString: String? { // 组合后供url使用
     let string = finalSelectedCategories.map { $0.rawValue }.joined(separator: ",")
     return string.isEmpty ? nil : string
 }
 */
