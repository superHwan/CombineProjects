//
//  ContentView.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/22.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var vm: PicStitcherViewModel
    var viewUIImage: UIImage {
        if let uiImg = vm.imagePreview {
            return uiImg
        }
        return AppConstants.Images.defaultUIImage
    }
    // MARK: 按钮可用状态
    @State private var clearIsDisabled = true
    @State private var saveIsDisabled = true
    @State private var addIsDisabled = false
    
    // 呈现待选图片视图
    @State private var isDisplayingPhotoPicker = false
    
    // MARK: 保存已拼接图片相关
    // 保存异常信息不使用 ViewModel 的属性，而使用主视图自身的属性值；成功信息使用 ViewModel 的属性
    @State private var isDisplayingErrorMessage = false // 是否保存失败
    @State private var isDisplayingSavedMessage = false // 是否保存成功
    @State private var lastErrorMessage = "" // 保存失败的信息
    
    // MARK: 视图尺寸
    @Environment(\.viewWidth) private var viewWidth
    @Environment(\.viewSize) private var viewSize
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Picture Stitcher")
                    .font(.largeTitle)
                    .bold()
                
                Spacer()
                
                Button {
                    vm.add()
                    isDisplayingPhotoPicker = true
                } label: {
                    Image(systemName: "plus")
                }
                .tint(.pink)
                .buttonStyle(.bordered)
                .disabled(addIsDisabled)
            }
            
            Image(uiImage: viewUIImage)
                .resizable()
                .frame(height: 300)
                .border(.gray, width: 2)
            
            Toggle("Stretch Image", isOn: $vm.isStretched)
            
            Button {
                vm.clear()
            } label: {
                Text("Clear")
                    .bold()
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(clearIsDisabled)
            
            Button {
                vm.save()
            } label: {
                Text("Save")
                    .bold()
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(saveIsDisabled)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
        .onChange(of: vm.lastSavedPhotoID, { _, _ in // 监测是否成功保存已拼接图片
            isDisplayingSavedMessage = true
        })
        .alert("Saved photo with id: \(vm.lastSavedPhotoID)", isPresented: $isDisplayingSavedMessage, actions: { // 成功保存的提示框
            Button("OK", role: .cancel) {
                dismiss()
            }
        })
        .alert(lastErrorMessage, isPresented: $isDisplayingErrorMessage, actions: {
            Button("OK", role: .cancel) {
                dismiss()
            }
        })
        .sheet(isPresented: $isDisplayingPhotoPicker, content: { // 勾选图片
            PhotosView()
                .presentationDetents([.large, .medium])
                .environmentObject(vm)
        })
        .onGeometryChange(for: CGSize.self, of: { proxy in
            proxy.size
        }, action: { containerSize in  // 获取视图尺寸，每次添加图片，都调用
            vm.environment.viewWidth = containerSize.width
            vm.environment.viewSize = containerSize
        })
        .onAppear { vm.bindMainView() }
        .onReceive(vm.updateUISubject, perform: updateUI) // 接收已选择的图片数
    }
    
    // 一次执行多个控件的更新（Add/Clear/Save按钮）
    func updateUI(photosCount: Int) {
        clearIsDisabled = photosCount <= 0 // 不可用状态
        saveIsDisabled = photosCount <= 0 || photosCount % 2 == 1
        addIsDisabled = photosCount >= 6
    }
}

#Preview {
    ContentView()
        .environmentObject(PicStitcherViewModel())
}
