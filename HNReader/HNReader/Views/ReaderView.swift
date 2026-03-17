//
//  ReaderView.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
import SwiftUI
import Combine

struct ReaderView: View {
    @Environment(\.dismiss) var dismiss
    
    @StateObject var viewModel: HackNewsViewModel
    @State private var isDisplayingErrorMessage = false
    @State private var currentDate = Date() // 视图创建时的日期
    private let timer = Timer.publish(every: 10, on: .main, in: .common) // 每10s触发一次
        .autoconnect()
        .eraseToAnyPublisher()
    
    private var filter: String {
        if viewModel.filters.isEmpty {
            return "Showing all stories"
        }
        return viewModel.filters.joined(separator: ", ")
    }
    
    var body: some View {
        NavigationStack {
            
            VStack(alignment: .leading) {
                Text("Filter: \(filter)")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)))
                
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        ForEach(viewModel.stories) { story in
                            StoryRowView(story: story, currentDate: currentDate)
                        }
                        .onReceive(timer) {
                            self.currentDate = $0
                        }
                    }
                }
            }
            .padding(10)
            .navigationTitle("\(viewModel.stories.count) Stories")
        }
        .alert(isPresented: $isDisplayingErrorMessage, error: viewModel.error, actions: {
            Button("OK", role: .cancel) {
                dismiss()
            }
        })
        .onReceive(viewModel.$error) { err in // 对比 onChange 哪个更好，onChange 要求 StoryError 实现 Equatable 协议
            isDisplayingErrorMessage = err == nil ? false : true
        }
    }
}

#Preview {
    let vm = PreviewService.shared.vm
    
    ReaderView(viewModel: vm)
}
