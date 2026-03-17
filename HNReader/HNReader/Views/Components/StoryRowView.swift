//
//  StoryRowView.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// Row View
import SwiftUI

struct StoryRowView: View {
    @Environment(\.colorScheme) var colorScheme
    var story: Story
    let currentDate: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            TimeBadge(time: story.time)
            
            Text(story.title)
                .font(.title)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading) // 防止位置偏移
            
            PostedBy(time: story.time, author: story.author, currentData: currentDate)
            
            Text(story.url)
                .foregroundStyle(colorScheme == .light ? .blue : .orange)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        // 断链效果
        .border(.gray)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .background(.white)
    }
}

#Preview {
    StoryRowView(story: AppConstants.Data.viewStory,
                 currentDate: Date())
    StoryRowView(story: AppConstants.Data.viewStory2,
                 currentDate: Date())
}
