//
//  JokeError.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/6.
//
// 网络请求→响应→解码→数据处理 的流程中可能出现的错误
// 注意：ChuckNorrisJokesAPI 中 Category 的来源只能是已有的，不接受用户自行输入，故不会出现地址异常
import Foundation

enum JokeError: Error {
    case networkError
    case invalidResponse(status: Int?, message: String?)
    case modelCreationError(reason: String?)
    case unexpectedError(error: Error)
}

extension JokeError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .networkError:
            return NSLocalizedString("network_error",
                                     value: "Network connect failed. Please check your network settings.",
                                     comment: "客户端网络层通用错误提示：断网、超时、SSL 错误、系统网络权限等")
        case .invalidResponse(let status, let message):
            let baseMessage =  NSLocalizedString("address_unreachable",
                                                 value: "Server returned invalid data (status: %@).",
                                                 comment: "无效响应提示")
            let statusCodeStr = status?.description ?? "unknown"
            let fullMessage = String(format: baseMessage, statusCodeStr)
            // 判空处理
            return message.flatMap { "\(fullMessage) Details: \($0)"} ?? fullMessage
        case .modelCreationError(let reason):
            let baseMessage = NSLocalizedString("model_creation_error",
                                     value: "Failed to create a new Joke object.",
                                     comment: "Joke 实例化失败")
            return reason.flatMap { "\(baseMessage) Reason: \($0)."} ?? baseMessage
        case .unexpectedError(let error):
            let baseMessage = NSLocalizedString("unexpected_error",
                                     value: "An unexpected error occurred. Please try again later.",
                                     comment: "未知异常提醒")
            
            #if DEBUG
            return "\(baseMessage) Debug Info: \(error)"
            #else
            return baseMessage
            #endif
        }
    }
}
