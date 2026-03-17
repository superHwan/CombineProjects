//
//  SettingsView.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var userSettings: Settings
    @State private var presentingAddKeywordView = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                List {
                    Section("Filter Keywords") {
                        ForEach(userSettings.keywords) { keyword in
                            Text(keyword.value)
                        }
                        .onMove(perform: moveKeyword)
                        .onDelete(perform: deleteKeyword)
                    }
                }
                .opacity(presentingAddKeywordView ? 0.5 : 1) // 动效
                .navigationTitle("Settings")
                
                AddKeywordView { newKeyword in
                    // 存储新关键词
                    let added = FilterKeyword(value: newKeyword.lowercased())
                    userSettings.keywords.append(added)
                    presentingAddKeywordView = false
                }
                .overlay(alignment: .topTrailing) {
                    Button {
                        presentingAddKeywordView = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.title2)
                            .padding(10)
                    }
                }
                .opacity(presentingAddKeywordView ? 1 : 0)
                .offset(y: -100) // 抬高
                
            }
            .animation(.easeInOut(duration: 0.5), value: presentingAddKeywordView)
            .toolbar {
                HStack(spacing: 10) {
                    // 新增按钮
                    Button {
                        presentingAddKeywordView = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    Divider()
                    
                    // 编辑按钮
                    EditButton()
                }
            }
        }
    }
    
    private func addKeyword() {
        presentingAddKeywordView = true
    }
    
    private func moveKeyword(from source: IndexSet, to destination: Int) {
        userSettings.keywords.move(fromOffsets: source, toOffset: destination)
    }
    
    // 一次删除一个
    private func deleteKeyword(at index: IndexSet) {
        userSettings.keywords.remove(at: index.first!)
    }
}

#Preview {
    let settings = PreviewService.shared.settings
    
    SettingsView()
        .environmentObject(settings)
}
