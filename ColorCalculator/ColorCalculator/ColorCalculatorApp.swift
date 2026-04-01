//
//  ColorCalculatorApp.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/27.
//

import SwiftUI

@main
struct ColorCalculatorApp: App {
    @StateObject private var vm = CCViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
