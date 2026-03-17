//
//  HNReaderApp.swift
//  HNReader
//
//  Created by Sanny on 2026/3/8.
//

import SwiftUI
import Combine

@main
struct HNReaderApp: App {
    let vm = HackNewsViewModel(dataSource: .network) // 正式环境
    
    private let userSettings = Settings()
    private var subscriptions = Set<AnyCancellable>()
    
    
    init() {
        // 值传递：Settings.keywords([FilterKeywork]) 绑定到 ViewModel.filters([String])
        userSettings.$keywords
            .map { keywords in // [FilterKeywork] -> [String]
                keywords.map { keyword in
                    return keyword.value
                }
            }
            .assign(to: \.filters, on: vm)
            .store(in: &subscriptions)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: vm)
                .environmentObject(userSettings) // 视图间共享，以直接或间接使用同一个 keywords
                .onAppear {
                    vm.fetchStories() // 每次打开获取最新的Stories
                }
        }
    }
}
