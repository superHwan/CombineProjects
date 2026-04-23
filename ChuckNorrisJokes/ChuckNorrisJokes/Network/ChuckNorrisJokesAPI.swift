//
//  ChuckNorrisJokesAPI.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/6.
//
import Foundation
import Combine

struct ChuckNorrisJokesAPI {
    /// 链接
    enum EndPoint {
        case random
        case givenCategories(String)
        
        static let urlPrefix = URL(string: "https://api.chucknorris.io/jokes/random")!
        
        var url: URL {
            switch self {
            case .random:
                return EndPoint.urlPrefix
            case .givenCategories(let categories): // 后缀如：?category=dev,science
                var url = EndPoint.urlPrefix
                url.append(queryItems: [URLQueryItem(name: "category", value: categories)])
                return url
            }
        }
    }
    
    /// 后台线程
    let apiQueue = DispatchQueue(label: "apiQueue", qos: .default, attributes: .concurrent)
    
    func joke(_ categoriesString: String?) -> AnyPublisher<Joke, JokeError> {
        var jokeURL: URL
        if let string = categoriesString {
            jokeURL = EndPoint.givenCategories(string).url
        } else {
            jokeURL = EndPoint.random.url
        }
        
        return URLSession.shared.dataTaskPublisher(for: jokeURL)
            .tryMap { (data, response) -> Data in // 擦除错误类型 any Error
                // HTTP 响应校验
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw JokeError.invalidResponse(status: nil, message: "非 HTTTP 响应")
                }
                
                // 状态码校验
                guard httpResponse.statusCode == 200 else {
                    let message = String(data: data, encoding: .utf8)
                    throw JokeError.invalidResponse(status: httpResponse.statusCode, message: message)
                }
                
                return data
            }
            .decode(type: Joke.self, decoder: JSONDecoder())
            .receive(on: apiQueue)
            .mapError { error -> JokeError in
                switch error {
                case is JokeError:
                    return error as! JokeError
                case is URLError:
                    return .networkError
                case is DecodingError:
                    return .modelCreationError(reason: error.localizedDescription)
                default:
                    return .unexpectedError(error: error)
                }
            }
            .eraseToAnyPublisher()
    }
}
