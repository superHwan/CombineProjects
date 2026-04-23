//
//  JokeService.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//
// JSON 解码
import Foundation

struct JokeService {
    static func fetchJokeFromBundle(fileName: String = "testJokeTravel") throws -> Joke {
        guard let fileURL = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NSError(domain: "FileNotFound", code: 404, userInfo: [NSLocalizedDescriptionKey : "JSON 文件未找到"])
        }
        let jsonData = try Data(contentsOf: fileURL)
        
        let decodedData = try JSONDecoder().decode(Joke.self, from: jsonData)
        return decodedData
    }
    
    static func fetchJokesFromBundle(fileName: String = "testJokes") throws -> [Joke] {
        guard let fileURL = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NSError(domain: "FileNotFound", code: 404, userInfo: [NSLocalizedDescriptionKey : "JSON 文件未找到"])
        }
        
        let jsonData = try Data(contentsOf: fileURL)
        
        let decodedData = try JSONDecoder().decode([Joke].self, from: jsonData)
        return decodedData
    }
}
