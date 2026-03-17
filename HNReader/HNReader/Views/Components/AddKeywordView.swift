//
//  AddKeywordView.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 添加新关键词
import SwiftUI

struct AddKeywordView: View {
    @State var newKeyword = ""
    var completed: (String) -> Void // 闭包参数-新增关键词，处理逻辑由调用处提供
    
    var body: some View {
        VStack(spacing: 40) {
            Text("Add New Keyword")
                .font(.largeTitle)
                .bold()
            
            TextField("Enter here", text: $newKeyword)
                .frame(width: 300)
                .padding()
                .background(RoundedRectangle(cornerRadius: 10).stroke(lineWidth: 2))
            
            Button("Add") {
                completed(newKeyword)
                newKeyword = ""
            }
            .frame(maxWidth: 100, maxHeight: 40)
            .font(.title2.bold())
            .foregroundStyle(newKeyword.isEmpty ? .gray.opacity(0.5) : .red)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .foregroundStyle(.white)
            )
            .disabled(newKeyword.isEmpty)
        }
        .padding(.vertical, 40)
        .frame(width: 350)
        .background(.gray.opacity(0.2)) // 底色
        .background(RoundedRectangle(cornerRadius: 10).stroke(lineWidth: 2)) // 明暗自适应边框
    }
}

#Preview {
    AddKeywordView { _ in
    }
}
