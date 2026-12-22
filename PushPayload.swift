//
//  PushPayload.swift
//  PushMessage
//
//  Created by Markus B. on 21.12.26.
//

struct PushPayload: Codable {
    let deviceId: String
    let title: String
    let body: String
}
