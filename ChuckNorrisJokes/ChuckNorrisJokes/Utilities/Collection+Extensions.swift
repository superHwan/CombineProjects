//
//  Collection+Extensions.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/16.
//
import Foundation
import CoreData

// CoreData 中获取到的数据的删除
extension Collection where Element == JokeEntity, Index == Int {
    func deleteJoke(at indexSet: IndexSet, in viewContext: NSManagedObjectContext) {
        for index in indexSet {
            viewContext.delete(self[index])
        }
        
        do {
            try viewContext.save()
        } catch {
            #if DEBUG
            fatalError("删除后，保存异常：\(#file), \(#function), \(error.localizedDescription)")
            #else
            print("删除后，保存异常：\(error.localizedDescription)")
            #endif
        }
    }
}
