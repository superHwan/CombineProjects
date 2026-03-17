//
//  StoryError.swift
//  HNReader
//
//  Created by Sanny on 2026/3/8.
//
// 网络请求→响应→解码→数据处理 的流程中可能出现的错误
import Foundation

enum StoryError: Error {
    case networkError
    case addressUnreachable(url: URL)
    case invalidResponse(status: Int?, message: String?)
    case missingRequiredField(field: String)
    case modelCreationError(reason: String)
    case unexpectedError(error: Error)
}

extension StoryError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .networkError:
            return NSLocalizedString("network_error",
                                     value: "Network connect failed. Please check your network settings.",
                                     comment: "客户端网络层通用错误提示：断网、超时、SSL 错误、系统网络权限等")
        case .addressUnreachable(let url):
            return NSLocalizedString("address_unreachable",
                                     value: "Failed to connect to \(url).",
                                     comment: "地址不可达")
        case .invalidResponse(let status, let message):
            let baseMessage = NSLocalizedString("invalid_response",
                                                value: "Server returned invalid data (Status: %@).",
                                                comment: "无效响应提示：%@ 替换为状态码（如 200，404），无状态码时显示 'unknown'")
            let statusCodeStr = status?.description ?? "unknown"
            let fullMessage = String(format: baseMessage, statusCodeStr) // 替换为状态码（NSLocalizedString 的使用）
            
            // 补充自定义的 message（非空）
            return message.flatMap { "\(fullMessage) Details: \($0)" } ?? fullMessage
        case .missingRequiredField(let field):
            return NSLocalizedString("missing_required_field",
                                     value: "Missing required field: \(field)",
                                     comment: "缺失必填的字段")
        case .modelCreationError(let reason):
            let baseMessage = NSLocalizedString("model_creation_error",
                                                value: "Failed to create a new Cart object.",
                                                comment: "Quake 实例化失败提示")
            return reason.isEmpty ? baseMessage : "\(baseMessage) Reason: \(reason)."
        case .unexpectedError(let error):
            let baseMessage = NSLocalizedString("unexpected_error",
                                                value: "An unexpected error occurred. Please try again later.",
                                                comment: "未知异常提示")
            // 开发环境打印底层错误，生成环境仅返回友好提示
            #if DEBUG
            return "\(baseMessage) Debug Info: \(error.localizedDescription)"
            #else
            return baseMessage
            #endif
        }
    }
}

/*
 样式：
 /* 客户端网络层通用错误：断网、超时、SSL 错误、系统网络权限等 */
 "client_network_error" = "Network connection failed. Please check your network settings."
 */
