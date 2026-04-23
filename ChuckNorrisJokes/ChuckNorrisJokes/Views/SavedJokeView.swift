//
//  SavedJokesView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/16.
//
// 功能：呈现CoreData 中的数据 + 检索 + 删除
import SwiftUI
import CoreData

struct SavedJokesView: View {
    @FetchRequest<JokeEntity>(sortDescriptors: [SortDescriptor(\.id)])
    private var jokes
    @Environment(\.managedObjectContext) var moc
    @State private var searchText: String = ""
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(searchResults) { joke in
                    Text(joke.viewValue)
                        .lineSpacing(10)
                }
                .onDelete { indexSet in
                    jokes.deleteJoke(at: indexSet, in: moc)
                }
                .listRowBackground(Color(.systemGray6))
            }
            .listRowSpacing(20)
            .navigationTitle("Saved Jokes")
            .searchable(text: $searchText)
            .scrollContentBackground(.hidden)
        }
    }
    
    // 不区分大小写，以小写进行匹配
    private var searchResults: [JokeEntity] {
        if searchText.isEmpty { // 无筛选
            return Array(jokes)
        }
        
        return jokes.filter {
            return ($0.value ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }
}

#Preview("Normal") {
    SavedJokesView()
        .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
}

#Preview("NavigationStack") {
    TabView {
        Tab {
            SavedJokesView()
        }
    }
    .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
}
