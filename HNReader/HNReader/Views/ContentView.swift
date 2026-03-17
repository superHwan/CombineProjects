//
//  ContentView.swift
//  HNReader
//
//  Created by Sanny on 2026/3/8.
//
import SwiftUI
import Combine

struct ContentView: View {
    @StateObject var viewModel: HackNewsViewModel
    
    var body: some View {
        TabView {
            Tab("Reader", systemImage: "newspaper") {
                ReaderView(viewModel: viewModel)
            }
            Tab("Settings", systemImage: "gear") {
                SettingsView()
            }
        }
    }
}

// 绑定关联
#Preview {
    let (vm, settings) = PreviewService.shared
    
    ContentView(viewModel: vm)
        .environmentObject(settings)
}
