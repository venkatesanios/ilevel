//
//  AppDelegate.swift
//  iLevel
//
//  Created by mac Air New on 4/15/22.
//

import UIKit
import UserNotifications
import FirebaseCore
import FirebaseMessaging

@main
class AppDelegate: UIResponder, UIApplicationDelegate,UNUserNotificationCenterDelegate,MessagingDelegate {

    let  gcmMessageIDKey = "gcm.Message_ID"
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.sound = .default
        content.title = "I-Level"
        
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        center.requestAuthorization(options: options)
        {
            (didAllow, error) in
            if !didAllow {
                print("User has declined notifications")
            }
        }
        center.delegate = self
        
        let sender = PushNotificationSender()
        sender.sendPushNotification(to: "token", title: "Notification title", body: "Notification body")
        
        if #available(iOS 10, *) {
            UNUserNotificationCenter.current().requestAuthorization(options: [.badge, .sound, .alert], completionHandler: { (granted, error) in })
            application.registerForRemoteNotifications()
        } else {
            let notificationSettings = UIUserNotificationSettings(types: [.badge, .alert, .sound], categories: nil)
            UIApplication.shared.registerUserNotificationSettings(notificationSettings)
            UIApplication.shared.registerForRemoteNotifications()
            
        }
        
        
        FirebaseApp.configure()
        Messaging.messaging().delegate = self
        application.registerForRemoteNotifications()
        MQTTServer.sharedInstanceMqtt.mqttSetting()
        MQTTServer.sharedInstanceMqtt.mqttConnect()
        return true
        
    }
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
         
           UserDefaults.standard.set(fcmToken, forKey: "token")

        let dataDict: [String: String] = ["token": fcmToken ?? ""]
        NotificationCenter.default.post(
          name: Notification.Name("FCMToken"),
          object: nil,
          userInfo: dataDict
        )
       
      }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data)
    {
        print("deviceToken",deviceToken)
        let apnsDeviceToken = deviceToken.map {String(format: "%02.2hhx", $0)}.joined()
        print("apnsDeviceToken",apnsDeviceToken)
    }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register: \(error)")
     }
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {
          print(userInfo)
      }
    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
         return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
 
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void)
    {
        if #available(iOS 14.0, *) {
           return completionHandler([.list, .banner, .sound])
            } else {
                return completionHandler([.alert, .badge, .sound])
            }
     }
     
    func application(_ application: UIApplication,didReceiveRemoteNotification notification: [AnyHashable : Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
       
         if ((application.applicationState == .inactive) || (application.applicationState == .active) || (application.applicationState == .background))
               {
                   print(" completionHandler([.alert,.badge,.sound])")
               }
               else
               {
                   print(" ELSE completionHandler([.alert,.badge,.sound])")
               }
               completionHandler(UIBackgroundFetchResult.newData)
       
      }
   
      func userNotificationCenter(_ center: UNUserNotificationCenter,
                                 didReceive response: UNNotificationResponse) async {
       let userInfo = response.notification.request.content.userInfo
          print(userInfo)
     }
    func application(_ application: UIApplication, open url: URL,
                       options: [UIApplication.OpenURLOptionsKey : Any]) -> Bool {
     
        return false
      }
 
  @available(iOS 13.0, *)
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
  for urlContext in URLContexts {
      let url = urlContext.url
   }
 }
    
    func applicationWillTerminate(_ application: UIApplication) {
        MQTTServer.sharedInstanceMqtt.disconnect()
    }

}

 
