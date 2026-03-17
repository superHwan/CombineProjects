//
//  TimeBadge.swift
//  HNReader
//
//  Created by Sanny on 2026/3/14.
//
// 时钟
import SwiftUI

struct TimeBadge: View {
    let time: TimeInterval
    
    private static var formatter: DateFormatter = {
        let formatter = DateFormatter()
//        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
    
    private var viewTime: String {
        TimeBadge.formatter.string(from: Date(timeIntervalSince1970: time))
    }
    
    var body: some View {
        Text(viewTime)
            .font(.headline)
            .padding(10)
            .foregroundStyle(.white)
            .background(.orange)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    TimeBadge(time: AppConstants.Data.viewStory.time)
}
