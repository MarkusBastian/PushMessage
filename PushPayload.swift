//
//  PushPayload.swift
//  PushMessage
//
//  Created by Markus B. on 21.12.26.
//

struct PushPayload: Codable {
    let iPhoneName: String
    let title: String
    let body: String
    let playSound: Bool
}
