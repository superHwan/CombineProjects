//
//  PicStitcherViewModel.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/23.
//
/* PhotosView <-> ViewModel <-> ContentView
 PhotosView 与 ViewModel 沟通：获取用户相册，用户勾选图片，将勾选图片传给 ViewModel
 ContentView 与 ViewModel 沟通
 -> 1. 两视图都需要使用 ViewModel 实例，且需为同一实例，故注入环境，从环境中获取对象
 */
import Combine
import UIKit
import Photos
import SwiftUI

class PicStitcherViewModel: ObservableObject {
    // MARK: 视图尺寸相关值
    var environment = EnvironmentValues()
    private var collageSize: CGSize { // 拼接后图片尺寸（环境值获取）
        CGSize(width: environment.viewWidth, height: AppConstants.Images.collageHeight)
    }
    private let collageSizeUIKit: CGSize = CGSize(width: ScreenSize.windowWidth, height: AppConstants.Images.collageHeight) // UIKit 获取
    @Published var isStretched: Bool = true // 默认为拉伸原图，保留完整图片（切换后，下次添加图片时会影响已选择的图片）
    
    // MARK: ContentView ViewModel
    private var subscriptions = Set<AnyCancellable>()
    private var images = CurrentValueSubject<[UIImage], Never>([]) // 用户勾选的图片集合
    @Published var imagePreview: UIImage? // 绑定到主屏幕，表示拼接后图片
    let updateUISubject = PassthroughSubject<Int, Never>() // 发布当前选定图片总数，供视图更新自身状态
    
    // MARK: save() 相关属性
    private(set) var lastSavedPhotoID = "" // 图片标识符
    private(set) var lastErrorMessage = "" // 保存图片时的异常信息
    
    // 辅助 photos picker 的使用
    private(set) var selectedPhotosSubject = PassthroughSubject<UIImage, Never>() // 用于发送勾选的单张图片
    
    func add() {
        selectedPhotosSubject = PassthroughSubject<UIImage, Never>() // 退出PhotosView时，已取消selectedPhotosSubject订阅，故需更新对象
        
        let newPhotos = selectedPhotosSubject
            .prefix(while: { [unowned self] _ in // 限制可选数量 < 6
                self.images.value.count < 6
            })
            .share() // 用于多重订阅，共享原始的selectedPhotosSubject
        
        newPhotos
            .map { [unowned self] newImage in
                self.images.value + [newImage] // 不修改 images.value 下返回添加了新图片的 [UIImage]
            }
            .assign(to: \.value, on: images)
            .store(in: &subscriptions)
    }
    
    /// 取消所有已勾选的图片
    func clear() {
        images.value = [] // 等价 images.send([])
    }
    
    private var collageSubscription: AnyCancellable?
    
    /// 订阅总选图 -> 先发出已选图片数，再转换成单个拼接图 -> 接收单图
    func bindMainView() {
        images
            .handleEvents(receiveOutput: { [weak self] imgs in
                self?.updateUISubject.send(imgs.count)
            })
            .map { imgs in
                UIImage.collage(images: imgs, size: self.collageSize, isStretched: self.isStretched)
            }
            .assign(to: &$imagePreview)
        
        
    }
    
    func save() {
        guard let image = imagePreview else {
            return // 没有待保存的图片
        }
        
        PhotoWriter.save(image)
            .sink { [unowned self] completion in // 无法保存已拼接的图片
                if case .failure(let error) = completion {
                    lastErrorMessage = error.description
                }
                clear()
            } receiveValue: { [unowned self] id in
                lastSavedPhotoID = id
            }
            .store(in: &subscriptions)
    }
    
    deinit {
        subscriptions.removeAll()
    }
    
    // MARK: photos picker
    private let imageManager = PHCachingImageManager() // 管理图片资源
    private(set) var thumbnails = [String: UIImage]() // 存图，根据localIdentifier读图
    private let thumbnailSize = CGSize(width: 200, height: 200) // 缩略图尺寸
    
    private var rImageTargetSize: CGSize { // 从相册获取的图片的尺寸
        environment.viewSize
    }
    @Published var isPhotosAuthorized: Bool = false // 相册访问授权状态（true: .authorized）
    
    
    /// 从设备库中获取给定的照片资源，当获取到照片后，要使用 sbuject 发送图片
    func selectImage(asset: PHAsset) {
        imageManager
            .requestImage(for: asset, targetSize: rImageTargetSize, contentMode: .aspectFill, options: nil) { [weak self] image, info in
                guard let self = self,
                      let image = image,
                      let info = info else { return }
                
                // 跳过相册中的缩略图
                if let isThumbnail = info[PHImageResultIsDegradedKey] as? Bool,
                   isThumbnail {
                    return
                }
                
                // 发送图片
                selectedPhotosSubject.send(image)
            }
    }
    
    /// 获取图片资源，并转缩略图 + 存储
    func enqueueThumbnail(asset: PHAsset) {
        guard thumbnails[asset.localIdentifier] == nil else { return } // 重复的图片
        
        imageManager
            .requestImage(for: asset, targetSize: thumbnailSize, contentMode: .aspectFill, options: nil) { image, _ in
                guard let image = image else { return } // 图片是否存在
                
                self.thumbnails[asset.localIdentifier] = image
            }
    }
    
    /// 已获得相册访问权时，返回按创建日期升序排序的相册资源
    func loadPhotos() -> PHFetchResult<PHAsset> {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        return PHAsset.fetchAssets(with: options)
    }
    
    /// 获取相册的访问权限（true - .authorized，false-其他）
    private func fetchPhotosAuthorizationStatus() {
        PHPhotoLibrary.isAuthorizedUpdated
            .receive(on: DispatchQueue.main)
            .assign(to: \.isPhotosAuthorized, on: self)
            .store(in: &subscriptions)
    }
    
    // MARK: init
    init() {
        fetchPhotosAuthorizationStatus()
    }
}
/*
 fetchObjectIDs found NULL fetch request, returning empty array
 */
