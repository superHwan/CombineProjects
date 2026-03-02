//
//  UIImage+Extensions.swift
//  PicStitcher
//
//  Created by Sanny on 2026/2/22.
//
import UIKit

extension UIImage {
    
    /// 拼接图片，1/2行，不定列
    /// - Parameters:
    ///   - images: 待拼接图片组
    ///   - size: 拼接后图片尺寸
    /// - Returns: 拼接后图片
    static func collage(images: [UIImage], size: CGSize, isStretched: Bool) -> UIImage {
        // 行列数
        let rows = images.count < 3 ? 1 : 2
        let columns = Int(round(Double(images.count) / Double(rows))) // 四舍五入值（限制 rows = 2，故只出现 0/5 的情况）
        // 单图目标尺寸
        let gridSize: CGSize = CGSize(width: round(size.width / CGFloat(columns)),
                                      height: round(size.height / CGFloat(rows)))
        
        // 创建图形渲染器的样式（scale 使用主屏幕比例，无需设置）
        let rendererFormat = UIGraphicsImageRendererFormat()
        rendererFormat.opaque = true // 背景非透明，默认黑色（false - 透明，等于容器的背景）
        
        // 创建图形渲染器，画布大小为 size
        let renderer = UIGraphicsImageRenderer(size: size, format: rendererFormat)
        
        // 拼图
        let image = renderer.image { (context) in
            // 修改背景为白色
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))
            
            for (index, img) in images.enumerated() { // 提供 index 用于位移
                // 调整图片到目标尺寸 + 定位(自身按序的列/行) -> 不同位置放置有序图片，达到拼接效果
                img
                    .scaled(gridSize, isStretched: isStretched) // 调整图片尺寸
                    .draw(at: CGPoint(x: CGFloat(index % columns) * gridSize.width,
                                      y: CGFloat(index / columns) * gridSize.height))
            }
        }
        
        return image
    }
    
    /// 调整图片到目标尺寸，根据要求进行 等/不等比例 缩放
    /// - Parameters:
    ///   - targetSize: 目标尺寸
    ///   - isStretched: 是否拉伸原图，true-拉伸，保留原图；false-原尺寸，裁剪原图
    /// - Returns: 目标尺寸下的图片
    func scaled(_ targetSize: CGSize, isStretched: Bool) -> UIImage {
        guard self.size != targetSize else { // 已为目标尺寸
            return self
        }
        
        // 调整后的宽/高
        // (targetSize.width / size.width): 缩放比例
        // 等比例缩放：覆盖目标尺寸，裁剪超尺寸部分
        let proportionalRatio = max(targetSize.width / size.width, targetSize.height / size.height)
        // 不等比例缩放：拉伸图片，保留原图
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        
        // 缩放后尺寸
        let width = size.width * (isStretched ? widthRatio : proportionalRatio)
        let height = size.height * (isStretched ? heightRatio : proportionalRatio)
        // 缩放后图片在目标尺寸画布中的位置和大小（x/y ->居中显示，width/height -> 大小）
        let scaledRect = CGRect(x: (targetSize.width / width) / 2.0,
                                y: (targetSize.height / height) / 2.0,
                                width: width,
                                height: height)
        
        // 创建图形渲染器，画布大小为 targetSize，超出画布的内容不会绘制
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        // 执行渲染
        let image = renderer.image { (context) in
            draw(in: scaledRect)
        }
        return image
    }
}
