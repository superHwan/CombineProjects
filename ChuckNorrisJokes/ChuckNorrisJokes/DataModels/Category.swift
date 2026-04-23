//
//  Category.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//

enum Category: String, CaseIterable, Codable, Identifiable {
    case animal, career, celebrity, dev, explicit, fashion, food, history, money, movie, music, political, religion, science, sport, travel
    
    var id: Self { self }
}
