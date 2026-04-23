//
//  ChuckNorrisJokesTests.swift
//  ChuckNorrisJokesTests
//
//  Created by Sanny on 2026/4/1.
//

import XCTest
@testable import ChuckNorrisJokes
import Combine
import SwiftUI

final class ChuckNorrisJokesTests: XCTestCase {
    var subscriptions = Set<AnyCancellable>()
    var vm: CNJViewModel!
    private lazy var error = DecodingError.valueNotFound(String.self, .init(codingPath: [], debugDescription: "值丢失"))

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        vm = CNJViewModel()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        subscriptions = []
    }
    
    // MARK: JokeService
    func test_fetchJokeFromBundle() throws {
        // Given
        let joke = try JokeService.fetchJokeFromBundle()
        // When
        // Then
        XCTAssertEqual(joke.value, "As an infant, Chuck Norris' parents gave him a toy hammer. He gave the world Stonehenge.")
    }
    func test_fetchJokesFromBundle() throws {
        // Given
        // When
        let jokes = try JokeService.fetchJokesFromBundle()
        // Then
        XCTAssertNotNil(jokes)
        XCTAssertEqual(jokes.count, 4) // 这里面的具体值拆出来可作Given部分
        XCTAssertEqual(jokes[1].value, "The problem of illegal immigration can be dramatically curtailed, if we put Chuck Norris at the border.")
        XCTAssertEqual(jokes[2].categoryString, "dev")
    }
    
    // MARK: fetch Joke
    // 由于没有指定 Category：成功获取后，新Joke 与 初始Joke 的 categoryString 值应不一致
    // 没有指定 Category
    // 测试：CNJViewModel 的 fetchJoke，经 joke.categoryString 测试
    func test_fetchRandomJokeSucceed() {
        // Given
        // 初始Joke 的值
        let originalCategoryString = vm.joke.categoryString
        let expection = self.expectation(description: #function)
        var newCategoryString: String = "nil"
        vm.$joke
            .dropFirst() // 跳过初始值，接收第一次fetchJoke() 后的值，不然只能接受到初始值
            .sink {
                newCategoryString = $0.categoryString
                expection.fulfill() // 异步操作完成
            }
            .store(in: &subscriptions)
        
        // When
        vm.fetchJoke()
        // Then
        waitForExpectations(timeout: 1) // 等待，直到收到 fullfill 或 超时 // 否则异常：Failed due to unwaited expectation 'test_fetchRandomJokeSucceed()'.
        XCTAssertNotEqual(originalCategoryString, newCategoryString, "Failed to retrieve Joke, Joke category string should not be \(originalCategoryString), but it is \(newCategoryString).")
    }
    // 指定 Category
    // 由于没有指定 Category：成功获取后，新Joke(travel) 与 初始Joke(travel) 的 categoryString 值应一致
    func test_fetchDevJokeSucceed() {
        // Given
        let expection = self.expectation(description: #function)
        let expected = "dev"
        var result: String = "nil"
        vm.$joke
            .dropFirst()
            .sink {
                result = $0.categoryString
                expection.fulfill()
            }
            .store(in: &subscriptions)
        // When
        vm.categoriesString = "dev"
        vm.fetchJoke()
        // Then
        waitForExpectations(timeout: 1)
        XCTAssertEqual(expected, result, "Joke Category expected to be \(expected) but was \(result)")
    }
    
    // MARK: Drag Gesture
    // 测试：CNJViewModel 的 updateEndState(_:)，经 $endState 测试
    func test_endStateFor49TranslationPercentIsUnDecided() throws {
        // Given
        let translationPercent = 0.49
        let expected = CNJViewModel.EndState.undecided
        var result = CNJViewModel.EndState.disliked
        vm.$endState
            .sink {
                result = $0
            }
            .store(in: &subscriptions)
        // When
        vm.updateEndState(translationPercent)
        // Then
        XCTAssert(expected == result , "Decision state expected to be \(expected) but was \(result)")
    }
    
    func test_endStateFor50TranslationPercentIsLiked() throws {
        // Given
        let translationPercent = 0.50
        let expected = CNJViewModel.EndState.liked
        var result = CNJViewModel.EndState.undecided
        vm.$endState
            .sink {
                result = $0
            }
            .store(in: &subscriptions)
        // When
        vm.updateEndState(translationPercent)
        // Then
        XCTAssert(expected == result , "Decision state expected to be \(expected) but was \(result)")
    }
    
    // 测试：CNJViewModel 的 updateCardBackground(_:)，经 $background 测试
    func test_backgroundForMinus50TranslationPercentIsRed() throws {
        // Given
        let translationPercent = -0.5
        let expected = Color("Red")
        var result: Color = .black
        vm.$background
            .sink {
                result = $0
            }
            .store(in: &subscriptions)
        // When
        vm.updateCardBackground(translationPercent)
        // Then
        XCTAssert(expected == result , "Background expected to be \(expected) but was \(result)")
    }
    
    // MARK: Category
    // 测试：CNJViewModel 的 clearAllSelected()，经 categoriesString 测试
    func test_noCategorySelected() throws {
        // Given
        let expected: String? = nil
        var result: String? = "travel"
        // When
        vm.tempSelectedCategories[Category.animal] = true
        vm.tempSelectedCategories[Category.dev] = true
        vm.confirmSelected()
        vm.clearAllSelected() // 清空
        result = vm.categoriesString
        // Then
        XCTAssert(expected == result , "Selected Category expected to be \(expected ?? "nil") but was \(result ?? "nil")")
    }
    
    // 测试：CNJViewModel 的 confirmSelected()，经 categoriesString 测试
    func test_selectedTravelAnddevAndFoodCategory() throws {
        // Given
        let travel: String = "travel"
        let food: String = "food"
        let dev: String = "dev"
        var result: String
        // When
        vm.tempSelectedCategories[Category.travel] = true
        vm.tempSelectedCategories[Category.dev] = true
        vm.tempSelectedCategories[Category.food] = true
        vm.confirmSelected()
        result = vm.categoriesString ?? "nil"
        // Then
        XCTAssertNotEqual(result, "nil", "Selected Category expected not nil, but was nil.")
        XCTAssert(result.contains(travel), "Selected Category expected to contain \(travel), but was \(result)")
        XCTAssert(result.contains(food), "Selected Category expected to contain \(travel), but was \(result)")
        XCTAssert(result.contains(dev), "Selected Category expected to contain \(travel), but was \(result)")
    }
}
