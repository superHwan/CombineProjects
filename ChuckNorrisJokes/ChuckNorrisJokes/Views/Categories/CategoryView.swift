//
//  CategoryView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/6.
//
import SwiftUI

struct CategoryView: View {
    let category: Category
    @EnvironmentObject var vm: CNJViewModel
    private var isSelected: Bool {
        vm.tempSelectedCategories[category] ?? false
    }
    
    var body: some View {
        
        Button {
            vm.tempSelectedCategories[category]?.toggle()
        } label: {
            Text(category.rawValue)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.leading, 10)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, maxHeight: 100, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(isSelected ? .red : .black).opacity(0.4))
    }
}

#Preview {
    CategoryView(category: .animal)
        .environmentObject(CNJViewModel())
    CategoryView(category: .celebrity)
        .environmentObject(CNJViewModel())
}
