//
//  PostedBy.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 刷新功能
import SwiftUI

struct PostedBy: View {
    let time: TimeInterval
    let author: String
    let currentData: Date
    
    private var relativeTimeFormatter = RelativeDateTimeFormatter() // 格式化器
    private var relativeTimeString: String {
        relativeTimeFormatter.localizedString(fromTimeInterval: time - currentData.timeIntervalSince1970)
    }
    
    init(time: TimeInterval, author: String, currentData: Date) {
        self.time = time
        self.author = author
        self.currentData = currentData
    }
    
    var body: some View {
        Text("\(relativeTimeString) by \(author)")
            .font(.headline)
            .foregroundColor(Color.gray)
    }
}

#Preview {
    PostedBy(time: PreviewService.previewStory.time,
             author: PreviewService.previewStory.author,
             currentData: Date())
    
    // 兜底值预览
//    PostedBy(time: AppConstants.Data.viewStory.time,
//             author: AppConstants.Data.viewStory.author,
//             currentData: Date())
}
