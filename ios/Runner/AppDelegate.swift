import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {

  var flutterLocalNotificationsPlugin: FlutterLocalNotificationsPlugin?

  override func application(
  _ application: UIApplication,
  didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // Initialize Firebase
    FirebaseApp.configure()

    // Register for push notifications
    UNUserNotificationCenter.current().delegate = self
    application.registerForRemoteNotifications()

    // Set Messaging delegate
    Messaging.messaging().delegate = self

    // Initialize flutter_local_notifications
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin()
    let settings = UNNotificationSettings()
    UNUserNotificationCenter.current().getNotificationSettings { (notificationSettings) in
      // Optional: You can handle permission status here
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Receive APNs Token and forward to FCM
  override func application(
  _ application: UIApplication,
  didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  // MARK: - FCM Messaging Delegate
  func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
    print(" New FCM Token: \(fcmToken ?? "")")
    // TODO: Send this token to your server if needed
  }

  // MARK: - UNUserNotificationCenterDelegate

  // Show notifications while app is in foreground
  func userNotificationCenter(
  _ center: UNUserNotificationCenter,
  willPresent notification: UNNotification,
  withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.alert, .sound, .badge])
  }

  // Handle notification tap
  func userNotificationCenter(
  _ center: UNUserNotificationCenter,
  didReceive response: UNNotificationResponse,
  withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    completionHandler()
  }
}
