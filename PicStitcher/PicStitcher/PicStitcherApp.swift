//
//  PicStitcherApp.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/22.
//

import SwiftUI

@main
struct PicStitcherApp: App {
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(PicStitcherViewModel())
        }
    }
}
