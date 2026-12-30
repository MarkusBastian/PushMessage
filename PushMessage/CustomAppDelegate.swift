//
//  CustomAppDelegate.swift
//  PushMessage
//
//  Created by Markus B. on 21.12.26.
//
import SwiftUI
import UserNotifications

class CustomAppDelegate: NSObject, UIApplicationDelegate {
    // This gives us access to the methods from our main app code inside the app delegate
    var app: PushMessageApp?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // This is where we register this device to recieve push notifications from Apple
        // All this function does is register the device with APNs, it doesn't set up push notifications by itself
        application.registerForRemoteNotifications()
        
        // Setting the notification delegate
        UNUserNotificationCenter.current().delegate = self
        
        return true
    }
    
//    func application(_ application: UIApplication,
//                       didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
//        // Once the device is registered for push notifications Apple will send the token to our app and it will be available here.
//        // This is also where we will forward the token to our push server
//        // If you want to see a string version of your token, you can use the following code to print it out
//        let stringifiedToken = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
//        print("stringifiedToken:", stringifiedToken)
//    }
    
    func registerForPushNotifications() {
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge, .criticalAlert]) { granted, error in
            guard granted else { return }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
}

extension CustomAppDelegate: UNUserNotificationCenterDelegate {
    // This function lets us do something when the user interacts with a notification
    // like log that they clicked it, or navigate to a specific screen
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
            print("Got notification title: ", response.notification.request.content.title)
        PushService.shared.titleText = response.notification.request.content.title
        PushService.shared.bodyText = response.notification.request.content.body
    }
    
    // This function allows us to view notifications in the app even with it in the foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        // These options are the options that will be used when displaying a notification with the app in the foreground
        // for example, we will be able to display a badge on the app a banner alert will appear and we could play a sound
        return [.badge, .banner, .list, .sound]
    }
}
