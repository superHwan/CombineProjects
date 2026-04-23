//
//  CoreDataStack.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//
import CoreData

class CoreDataStack {
    
    static let shared = CoreDataStack()
    
    static let preview: CoreDataStack = {
        let coreDataStack = CoreDataStack(forPreview: true)
        let viewContext = coreDataStack.persistentContainer.viewContext
        JokeEntity.makePreviews(in: viewContext)
        return coreDataStack
    }()
    
    private let forPreview: Bool
    private init(forPreview: Bool = false) {
        AppDataTransformer.register() // 注册转换器（暂未使用）
        self.forPreview = forPreview
    }
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "JokeDataModel")
        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("Failed to retrieve a persistent store description.")
        }
        
        if forPreview {
            description.url = URL(filePath: "/dev/null", directoryHint: .notDirectory)
        }
        
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        
        return container
    }()
}
