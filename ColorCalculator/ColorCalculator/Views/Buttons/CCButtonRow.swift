//
//  CCButtonRow.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// 按钮行
import SwiftUI

struct CCButtonRow: View {
    @EnvironmentObject var vm: CCViewModel
    let row: Int
    
    var body: some View {
        HStack {
            Spacer()
            CCButton(text: vm.buttonTextValues[0 + 3 * row])
            Spacer()
            CCButton(text: vm.buttonTextValues[1 + 3 * row])
            Spacer()
            CCButton(text: vm.buttonTextValues[2 + 3 * row])
            Spacer()
        }
    }
}

#Preview {
    CCButtonRow(row: 1)
        .environmentObject(CCViewModel())
        .background(Color.blue)
}
