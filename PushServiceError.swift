//
//  PushServiceError.swift
//  PushMessage
//
//  Created by Markus B. on 21.12.26.
//
import Foundation

enum PushServiceError: Error, LocalizedError {
    case invalidURL
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The push server URL is invalid."
        case .badStatus(let code):
            return "The push server responded with status code: \(code)."
        }
    }
}
