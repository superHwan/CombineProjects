//
//  JokeHomeView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/19.
//
// 效果：点击切换栏后，切换至对应页面 + 切换栏字体加粗加大及出现下划线
import SwiftUI
import CoreData

struct JokeHomeView: View {
    @State private var selectedTab: Int = 0
    private var tabTitles: [String] = ["Joke", "Category"]
    
    var body: some View {
        VStack(spacing: 0) {
            topTabBar
            tabViewPages
        }
    }
    
    // 顶部切换栏（也可以 Picker）
    private var topTabBar: some View {
        HStack {
            ForEach(tabTitles, id: \.self) { title in
                let index = tabTitles.firstIndex(of: title)! // 获取索引
                
                Button {
                    selectedTab = index
                } label: {
                    VStack {
                        Text(title)
                            .foregroundStyle(.black)
                            .font(selectedTab == index ? .headline.bold() : .callout)
                            
                        
                        Rectangle() // 模拟下划线
                            .frame(height: 2)
                            .foregroundStyle(.red)
                            .opacity(selectedTab == index ? 1 : 0)
                    }
                }
                .frame(width: 100)
            }
        }
    }
    
    // 切换页面
    private var tabViewPages: some View {
        TabView(selection: $selectedTab) {
            JokeCardPageView()
                .tag(0)
            CategoriesView()
                .tag(1)
        }
        .tabViewStyle(.page(indexDisplayMode: .never)) // 隐藏分页器
    }
}

#Preview {
    JokeHomeView()
        .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
        .environmentObject(CNJViewModel())
}
