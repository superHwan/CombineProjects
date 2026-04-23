//
//  ContentView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/1.
//

import SwiftUI
import CoreData

struct ContentView: View {
    
    var body: some View {
        JokeView()
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
        .environmentObject(CNJViewModel())
}
