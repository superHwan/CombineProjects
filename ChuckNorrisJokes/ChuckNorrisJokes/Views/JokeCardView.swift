//
//  JokeCardView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/7.
//
// 卡片外观
import SwiftUI

struct JokeCardView: View {
    let size: CGSize
    @EnvironmentObject var vm: CNJViewModel
    
    var body: some View {
        VStack(alignment: .trailing) {
            Text(vm.joke.value)
                .font(.largeTitle)
                .fontDesign(.monospaced)
                .minimumScaleFactor(0.2) // 宽高不足，缩小字体
                .allowsTightening(true) // 宽高不足，缩小间距
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .padding(.horizontal, 20)
            
            CardLabelView(category: vm.joke.categoryString)
            
        }
        .frame(width: min(size.width * 0.7, AppConstants.ViewSize.cardMaxWidth),
               height: min(size.height * 0.7, AppConstants.ViewSize.cardMaxHeight))
        .padding(20)
    }
}

#Preview("iPhone 17 Pro") {
    JokeCardView(size: .init(width: 402, height: 778))
        .background(Color("Gray"))
        .environmentObject(CNJViewModel())
}

#Preview("iPad 13-inch") {
    JokeCardView(size: .init(width: 1032.0, height: 1319.0))
        .environmentObject(CNJViewModel())
}
