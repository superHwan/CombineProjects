//
//  JokeView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/14.
//
// 也可以在这里获取 size 然后传递给 JokeCardPageView
import SwiftUI
import CoreData

struct JokeView: View {
    
    var body: some View {
        TabView {
            Tab {
                JokeHomeView()
            } label: {
                Label("Home", systemImage: "house")
            }

            Tab {
                SavedJokesView()
            } label: {
                Label("Me", systemImage: "list.bullet")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

#Preview {
    JokeView()
        .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
        .environmentObject(CNJViewModel())
}
