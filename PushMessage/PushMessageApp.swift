//
//  PushMessageApp.swift
//  PushMessage
//
//  Created by Markus B. on 15.12.26.
//

import SwiftUI

@main
struct PushMessageApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: CustomAppDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear(perform: {
                    // this makes sure that we are setting the app to the app delegate as soon as the main view appears
                    appDelegate.app = self
                    appDelegate.registerForPushNotifications()
                })
        }
    }
}
