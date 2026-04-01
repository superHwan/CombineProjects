//
//  ColorCalculatorTests.swift
//  ColorCalculatorTests
//
//  Created by Sanny on 2026/3/27.
//

import XCTest
import Combine
@testable import ColorCalculator

final class ColorCalculatorTests: XCTestCase {
    var subscriptions = Set<AnyCancellable>()
    var vm: CCViewModel!
    

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        vm = CCViewModel()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        subscriptions = []
    }

    // MARK: - configure() 的测试
    /// 测：当hexText = "#BC8F8F"时，englishName = "rosyBrown", chineseName = "玫瑰棕", rgba = "188, 143, 143, 255", color 基于 rgba 建立，故不测
    func testCorrectSubscription() throws {
        // Given
        let expectedEnglishName =  "rosyBrown 100%"
        let expectedChineseName = "玫瑰棕 100%"
        let expectedRgba = "188, 143, 143, 255"
        
        // When
        // 模拟操作
        vm.hexText = "#BC8F8F"
        
        // Then
        vm.$englishName
            .sink {
                XCTAssert($0 == expectedEnglishName, "English Name expected to be \(expectedEnglishName) but was \($0)")
            }
            .store(in: &subscriptions)
        vm.$chineseName
            .sink {
                XCTAssert($0 == expectedChineseName, "Chinese Name expected to be \(expectedChineseName) but was \($0)")
            }
            .store(in: &subscriptions)
        vm.$rgbaText
            .sink {
                XCTAssert($0 == expectedRgba, "English Name expected to be \(expectedRgba) but was \($0)")
            }
            .store(in: &subscriptions)
    }

    // MARK: - process() 的测试
    // "AC" 按钮：清除所有内容，只剩 "#"
    func testProcessAC() throws {
        // Given
        let expectedHexText = "#"
        
        // When
        vm.hexText = "#BC8F8F"
        vm.process(AppConstants.allClear) // 操作
        // Then
        vm.$hexText
            .sink {
                XCTAssert($0 == expectedHexText, "hexText expected to be \(expectedHexText) but was \($0)")
            }
            .store(in: &subscriptions)
    }
    
    // "x" 按钮：使用两次，删除最后两个字符
    func testProcessDeleteLastTwoCharacters() throws {
        // Given
        let expectedHexText = "#BC8F"
        
        // When
        vm.hexText = "#BC8F8F"
        vm.process(AppConstants.backspace) // 操作
        vm.process(AppConstants.backspace) // 操作
        // Then
        vm.$hexText
            .sink {
                XCTAssert($0 == expectedHexText, "hexText expected to be \(expectedHexText) but was \($0)")
            }
            .store(in: &subscriptions)
    }
    
    // 普通按钮：使用两次 00，与已有的"#BE0000" 形成 "#BE000000"
    // hexText = "#BE000000"时，englishName = "black 74%", chineseName = "纯黑 74%", rgba = "0, 0, 0, 190", color 基于 rgba 建立，故不测
    func testProcessAddTowCharacters() throws {
        // Given
        let expectedHexText = "#BE000000"
        let expectedEnglishName =  "black 74%"
        let expectedChineseName = "纯黑 74%"
        let expectedRgba = "0, 0, 0, 190"
        
        // When
        vm.hexText = "#BE0000"
        vm.process("0") // 操作
        vm.process("0") // 操作
        // Then
        vm.$hexText
            .sink {
                XCTAssert($0 == expectedHexText, "hexText expected to be \(expectedHexText) but was \($0)")
            }
            .store(in: &subscriptions)
        vm.$englishName
            .sink {
                XCTAssert($0 == expectedEnglishName, "English Name expected to be \(expectedEnglishName) but was \($0)")
            }
            .store(in: &subscriptions)
        vm.$chineseName
            .sink {
                XCTAssert($0 == expectedChineseName, "Chinese Name expected to be \(expectedChineseName) but was \($0)")
            }
            .store(in: &subscriptions)
        vm.$rgbaText
            .sink {
                XCTAssert($0 == expectedRgba, "English Name expected to be \(expectedRgba) but was \($0)")
            }
            .store(in: &subscriptions)
    }
}
