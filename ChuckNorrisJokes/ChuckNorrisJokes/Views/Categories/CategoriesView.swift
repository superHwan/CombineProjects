//
//  CategoriesView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/6.
//
import SwiftUI

struct CategoriesView: View {
    let columns = [GridItem(), GridItem()]
    @EnvironmentObject var vm: CNJViewModel
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top) {
                Text("Category")
                    .font(.largeTitle.bold())
                Spacer()
                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        vm.clearAllSelected()
                    } label: {
                        Text("Clear")
                    }
                    
                    Button {
                        vm.confirmSelected()
                    } label: {
                        Text("Confirm")
                    }
                }
                .font(.title.bold())
                .buttonStyle(.borderedProminent)
            }
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(Category.allCases) { category in
                        CategoryView(category: category)
                    }
                }
            }
        }
        .padding(10)
    }
}

extension Button {
    func buttonRedStyle() -> some View {
        self
            .bold()
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 10).stroke(.red, lineWidth: 1))
            .foregroundStyle(.red)
    }
}

#Preview {
    CategoriesView()
        .environmentObject(CNJViewModel())
}

#Preview("WithTab") {
    TabView {
        CategoriesView()
            .environmentObject(CNJViewModel())
    }
}
