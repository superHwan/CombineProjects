//
//  PHPhotoLibrary+Extensions.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/25.
//
// 获取相册访问权限：启动时处理化 + 前台校验 + 缓存对比
// 供 ViewModel 订阅，传递给 PhotosView 使用
import Photos
import Combine
import UIKit

extension PHPhotoLibrary {
    // MARK: 仅执行一次，不会感知变化
    /// 缓存用户权限状态
    static var isAuthorized = Future<Bool, Never> { promise in
        fetchAuthorizationStatus { status in
            promise(.success(status))
        }
    }
    
    static var isAuthorizedAsync = Future<Bool, Never> { promise in
        Task {
            let status = await fetchAuthorizationStatusAsync()
            promise(.success(status)) // 传递授权结果
        }
    }
    
    // MARK: 感知权限变化
    private static var foregroundObserver: AnyCancellable? // 存储前台监听的订阅
    private static var hasFetched = false // 权限是否已初始化
    private static var isObserverAdded = false // 前台监听是否已添加
    
    private static let _authorizationStatus = CurrentValueSubject<Bool, Never>(false) // 以Publisher的形式缓存最新权限值
    
    static var isAuthorizedUpdated: AnyPublisher<Bool, Never> {
        initializeAuthorization()
        return _authorizationStatus.eraseToAnyPublisher()
    }
    
    private static func initializeAuthorization() {
        guard !hasFetched else { return }
        
        fetchAndUpdateAuthorizationStatus(forceUpdate: false) // 初始化权限（仅一次）
        hasFetched = true
        addForegroundObserver() // 添加前台监听（仅一次）
    }
    
    // 只需调用一次，每次 app 切前台，都执行sink闭包内容
    /// 监听 App 状态（后台切回前台），以处理相册访问权限可能被修改的情况
    private static func addForegroundObserver() {
        guard !isObserverAdded else { return } // 用于防止其他方法再调用，造成重复注册的情况
        isObserverAdded = true
        
        foregroundObserver = NotificationCenter.default
            .publisher(for: UIApplication.willEnterForegroundNotification) // 前台通知监听
            .receive(on: DispatchQueue.main)
            .sink(receiveValue: { _ in
                // 切回前台时，重新请求权限（对比缓存，不一致则更新）
                fetchAndUpdateAuthorizationStatus(forceUpdate: false)
            })
    }
    
    /// 请求权限，并对比最新权限与旧权限是否一致，不一致则更新
    private static func fetchAndUpdateAuthorizationStatus(forceUpdate: Bool = true) {
        Task {
            let newStatus = await fetchAuthorizationStatusAsync()
            if newStatus != _authorizationStatus.value || forceUpdate {
                _authorizationStatus.send(newStatus) // 更新subject值，获得最新权限
            }
        }
    }
    
    
    // MARK: 异步权限请求
    // 判断用户是否已授予可读写相册的权限，已授权 - 直接提供给传入的闭包使用，未授权 - 请求再次授权（仅出现一次），并将新状态提供给传入的闭包
    // 此处 callback 对齐 requestAuthorization(for:handle:) 中 handle 代表的 闭包异步
    /// 获取用户相册的当前授权状态，未授权则再次请求授权（基于闭包异步GCD）
    private static func fetchAuthorizationStatus(callback: @escaping (Bool) -> Void) {
        let currentlyAuthorized = authorizationStatus(for: .readWrite) == .authorized // 判断是否已授权
        
        // 已授权：传递 Bool 信息
        guard !currentlyAuthorized else {
            DispatchQueue.main.async {
                callback(currentlyAuthorized)
            }
            return
        }
        
        // 未授权
        requestAuthorization(for: .readWrite) { newStatus in
            DispatchQueue.main.async {
                callback(newStatus == .authorized)
            }
        }
    }
    
    /// 获取用户相册的当前授权状态，未授权则再次请求授权（基于Concurrency异步）
    static func fetchAuthorizationStatusAsync() async -> Bool {
        let currentlyAuthorized = authorizationStatus(for: .readWrite) == .authorized // 判断是否已授权
        
        // 已授权：传递 Bool 信息
        if currentlyAuthorized {
            return true
        }
        
        // 未授权：重新授权
        let newlyAuthorizedStatus = await requestAuthorization(for: .readWrite)
        return newlyAuthorizedStatus == .authorized
    }
}
