//
//  AppConstants.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/2.
//
import Foundation
struct AppConstants {
    struct Data {
        static var viewTravelJoke = Joke(id: "8l-mg2v1s-kz1p6uz5mdmg",
                                         categories: [.travel],
                                         value: "As an infant, Chuck Norris' parents gave him a toy hammer. He gave the world Stonehenge.")
    }
    
    struct ViewSize {
        // 3:5
        static let cardMaxWidth: CGFloat = 300
        static let cardMaxHeight: CGFloat = 500
    }
}
