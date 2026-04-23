//
//  AppDataTransformer.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//
import Foundation
import UIKit

class AppDataTransformer: NSSecureUnarchiveFromDataTransformer {
    // Make sure your types are in the allowed class list
    override static var allowedTopLevelClasses: [AnyClass] {
//        return [JokeCategoriesSpecification.self]
        return [NSArray.self, NSString.self]
    }
    
    /// Registers the transformer
    public static func register() {
        let name = NSValueTransformerName(String(describing: AppDataTransformer.self))
        ValueTransformer.setValueTransformer(AppDataTransformer(), forName: name)
    }
}
