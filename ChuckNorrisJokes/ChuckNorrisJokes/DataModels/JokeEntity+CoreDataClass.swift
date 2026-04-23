//
//  JokeEntity+CoreDataClass.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/3.
//
//
//
import Foundation
import CoreData
import UIKit


public typealias JokeEntityCoreDataClassSet = NSSet

@objc(JokeEntity)
class JokeEntity: NSManagedObject, Identifiable {
    @NSManaged var id: String?
    @NSManaged var categories: [String]?
    @NSManaged var value: String?
    
    @nonobjc class func fetchRequest() -> NSFetchRequest<JokeEntity> {
        return NSFetchRequest<JokeEntity>(entityName: "JokeEntity")
    }
}

// MARK: - SwiftUI
extension JokeEntity {
    var viewValue: String {
        value ?? "N/A"
    }
    // 该项目使用不到 + 数组内仅有一个值
    var viewCategories: String {
        if let categories = categories as? [Category] {
            return categories.map {
                $0.rawValue
            }
            .joined(separator: ", ")
        }
        return "N/A"
    }
    
    /// 预览 (canvas) 用的单个 JokeEntity
    static var preview: JokeEntity {
        let joke = AppConstants.Data.viewTravelJoke
        // 不能使用上下文，故直接构造一个临时对象
        let entity = JokeEntity(context: NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType))
        entity.id = joke.id
        let stringCategories = joke.categories.map { $0.rawValue }
        entity.categories = stringCategories
        
        entity.value = joke.value
        return entity
    }
    
    /// 提供预览用数据
    @discardableResult
    static func makePreviews(in viewContext: NSManagedObjectContext) -> [JokeEntity] {
        var jokeEntities = [JokeEntity]()
        do {
            let jokes = try JokeService.fetchJokesFromBundle()
            for joke in jokes {
                let jokeEntity = JokeEntity(context: viewContext, joke: joke)
                jokeEntities.append(jokeEntity)
            }
        } catch {
            // 失败返回兜底数据
            let fallback = AppConstants.Data.viewTravelJoke
            let jokeEntity = JokeEntity(context: viewContext, joke: fallback)
            return [jokeEntity]
        }
        
        return jokeEntities
    }
    
    /// 便利初始化器，用在将 Joke -> JokeEntity
    convenience init(context: NSManagedObjectContext, joke: Joke) {
        self.init(context: context)
        self.id = joke.id
        self.categories = joke.categories.map { $0.rawValue }
        self.value = joke.value
    }
    
    // 随机获取，需检查新增元素是否已存在：已存在-跳过，不存在-保存
    /// 保存功能
    static func save(joke: Joke, context: NSManagedObjectContext) {
        // 创建请求
        let request = JokeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", joke.id as CVarArg)
        
        do {
            // 根据请求获取值
            let existingJokeEntities = try context.fetch(request)
            
            // 已存在：直接跳过
            if let existing = existingJokeEntities.first {
                return
            }
            
            // 不存在：新建
            let _ = JokeEntity(context: context, joke: joke)
            if context.hasChanges {
                try context.save()
            }
        } catch {
            #if DEBUG
            fatalError("CoreData 保存失败：\(#file), \(#function), \(error.localizedDescription)")
            #else
            print("CoreData 保存失败：\(error.localizedDescription)") // 可再修改
            #endif
        }
    }
    
    
}
