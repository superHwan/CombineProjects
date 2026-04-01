//
//  CCButtonRows.swift
//  ColorCalculator
//
//  Created by Sanny on 2026/3/29.
//
// 按钮盘
import SwiftUI

struct CCButtonRows: View {
    @EnvironmentObject var vm: CCViewModel
    // 行数
    private var range: Range<Int> {
        let max = (vm.buttonTextValues.count + 1) / 3
        return 0..<max
    }
    
    var body: some View {
        ForEach(range) {
            Spacer()
            CCButtonRow(row: $0)
            Spacer()
        }
    }
}

#Preview {
    CCButtonRows()
        .environmentObject(CCViewModel())
        .background(.blue)
}
