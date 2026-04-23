//
//  ChuckNorrisJokesApp.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/1.
//

import SwiftUI
import CoreData

@main
struct ChuckNorrisJokesApp: App {
    @StateObject private var vm = CNJViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, CoreDataStack.shared.persistentContainer.viewContext)
                .environmentObject(vm)
        }
    }
}
