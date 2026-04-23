//
//  Joke.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//

struct Joke:Identifiable, Codable {
    let id: String
    let categories: [Category]
    let value: String
    
    enum CodingKeys: CodingKey {
        case id
        case categories
        case value
    }
    
    // 不使用 nonisolated：Main actor-isolated conformance of 'Joke' to 'Decodable' cannot be used in nonisolated context; this is an error in the Swift 6 language mode
    nonisolated init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.categories = try container.decode([Category].self, forKey: .categories)
        self.value = try container.decode(String.self, forKey: .value)
    }
    
    init(id: String, categories: [Category], value: String) {
        self.id = id
        self.categories = categories
        self.value = value
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        // [Category] -> [String]
        let stringCategories = categories.map { $0.rawValue }
        try container.encode(stringCategories, forKey: .categories)
        
        try container.encode(self.value, forKey: .value)
    }
}

extension Joke {
    var categoryString: String {
        if let category = categories.first {
            return category.rawValue
        }
        return "" // 以无分组状态获取对象时，categories的值为""
    }
}
