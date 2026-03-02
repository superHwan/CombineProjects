//
//  PhotoWriter.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/25.
//
// 将拼接图片保存到磁盘，使用到 基于回调的 Photos API 实现保存功能 和 使用 Future 保存操作结果并可订阅以传递结果
import Photos
import Combine
import UIKit

class PhotoWriter {
    /// 将给定的图片异步存储到磁盘，并将结果通过 Future 发布给其订阅者
    static func save(_ image: UIImage) -> Future<String, PhotoWriterError> {
        Future { promise in
            do {
                // 单例模式下，同步执行对照片库的更改操作
                try PHPhotoLibrary.shared().performChangesAndWait {
                    let request = PHAssetChangeRequest.creationRequestForAsset(from: image) // 创建一个存储图片的请求
                    guard let savedAssetID = request.placeholderForCreatedAsset?.localIdentifier else { // 获取新创建的 asset 的标识符
                        return promise(.failure(.couldNotSavePhoto))
                    }
                    
                    promise(.success(savedAssetID))
                    print("PhotoWriter save(): success \(savedAssetID)")
                }
            } catch {
                // 未知在保存图片的确切异常，故打包为 .generic(error)
                promise(.failure(.generic(error)))
            }
        }
    }
    
    enum PhotoWriterError: Error, CustomStringConvertible {
        case couldNotSavePhoto
        case generic(Error)
        
        var description: String {
            switch self {
            case .couldNotSavePhoto:
                return "Unable to save photo, you can grant access to PicStitcher from the Settings app."
            case .generic(let error):
                return "unknown error：\(error.localizedDescription)"
            }
        }
    }
}
