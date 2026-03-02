//
//  PhotosView.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/23.
//
// 用以呈现相册，并勾选待拼接的图片
import SwiftUI
import Photos
import Combine

struct PhotosView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var vm: PicStitcherViewModel
    
    @State private var photos = PHFetchResult<PHAsset>() // 设备相册资源（图片、视频、实况，忽略缩略图）
    @State private var imageManager = PHCachingImageManager() // 协助检索或生成预览缩略图
    @State private var isDisplayingUnauthorizedMessage = false // 授权状态
    
    let columns: [GridItem] = [GridItem(.adaptive(minimum: 100, maximum: 200))]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns) {
                    ForEach((0..<photos.count), id: \.self) { index in
                        let asset = photos[index]
                        let _ = vm.enqueueThumbnail(asset: asset) // 以缩略图的形式存储图片
                        
                        Button {
                            vm.selectImage(asset: asset) // 指定为待拼接图片
                            let _ = print("tap PhotosView")
                        } label: {
                            Image(uiImage: vm.thumbnails[asset.localIdentifier] ?? AppConstants.Images.defaultUIImage)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
            .navigationTitle("Photos")
            .toolbar {
                Button("Close", role: .cancel) {
                    dismiss()
                }
            }
        }
        .onChange(of: vm.isPhotosAuthorized, { _, _ in // 更新授权状态
            isDisplayingUnauthorizedMessage = !vm.isPhotosAuthorized
        })
        .alert("No Access To Camera Roll", isPresented: $isDisplayingUnauthorizedMessage, actions: {}, message: {
            Text("You can grant access to PicStitcher from the Settings app.")
        })
        .task {
            isDisplayingUnauthorizedMessage = !vm.isPhotosAuthorized // 获得最初的授权状态
            
            // 根据相册的授权状态进行处理：已授权 - 获取相册资源
            if vm.isPhotosAuthorized {
                self.photos = vm.loadPhotos()
            }
        }
        .onDisappear {
            // 已选择完图片，则无图片需发送，取消订阅
            vm.selectedPhotosSubject.send(completion: .finished)
        }
    }
}

#Preview {
    PhotosView()
        .environmentObject(PicStitcherViewModel())
}
/*
 闭包异步 + 无isPhotosAuthorized属性 时，获取相册访问权限：
 .onAppear {
     PHPhotoLibrary.fetchAuthorizationStatus { status in
         if status {
             self.photos = vm.loadPhotos()
         }
     }
 }
 */
