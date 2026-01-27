import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, MessagingDelegate {

    override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // ---------------- FIREBASE ----------------
        FirebaseConfiguration.shared.setLoggerLevel(.debug)
        FirebaseApp.configure()
        print("🔥 Firebase Configured")

        // ---------------- NOTIFICATION DELEGATES ----------------
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self

        // Register for APNs
        application.registerForRemoteNotifications()

        // ---------------- FLUTTER METHOD CHANNEL (WIDGET) ----------------
        if let controller = window?.rootViewController as? FlutterViewController {

            let widgetChannel = FlutterMethodChannel(
                name: "news_widget",
                binaryMessenger: controller.binaryMessenger
            )

            widgetChannel.setMethodCallHandler { call, result in

                // -------- UPDATE TRENDING WIDGET --------
                if call.method == "updateTrendingWidget" {

                    guard let articles = call.arguments as? [[String: Any]] else {
                        result(false)
                        return
                    }

                    // Save to App Group
                    let defaults = UserDefaults(suiteName: "group.com.news.crescendowidget")
                    defaults?.set(articles, forKey: "trending_articles")

                    // Refresh widget
                    //WidgetCenter.shared.reloadAllTimelines()
                    
                    if #available(iOS 14.0, *) {
                        WidgetCenter.shared.reloadAllTimelines()
                    }

                    result(true)
                } else {
                    result(FlutterMethodNotImplemented)
                }
            }
        }

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // ---------------- APNs TOKEN ----------------
    override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        print("📡 APNs token received")
        Messaging.messaging().apnsToken = deviceToken
        super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    }

    // ---------------- FCM TOKEN ----------------
    func messaging(
    _ messaging: Messaging,
    didReceiveRegistrationToken fcmToken: String?
    ) {
        print("🔥 FCM Token: \(fcmToken ?? "")")
    }

    // ---------------- FOREGROUND NOTIFICATIONS ----------------
    override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
    @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.alert, .sound, .badge])
    }
}
