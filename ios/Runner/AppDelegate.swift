import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Notifications locales et push affichées au premier plan
    // (flutter_local_notifications + firebase_messaging).
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    // Cycle de vie UIScene, obligatoire pour une app compilée avec le SDK
    // iOS 27 (sinon elle ne démarre pas sur iOS 27). La fenêtre est créée
    // plus tard par FlutterSceneDelegate (voir UIApplicationSceneManifest
    // dans Info.plist). Les plugins sont enregistrés dès maintenant, avant
    // `super` : firebase_messaging doit être là au lancement pour transmettre
    // l'appui sur la notification qui a ouvert l'application.
    GeneratedPluginRegistrant.register(with: self)
    // Certains plugins (AdMob, Stripe) cherchent encore la fenêtre via
    // UIApplication.delegate.window : on y recopie celle de la scène.
    NotificationCenter.default.addObserver(
      forName: UIWindow.didBecomeKeyNotification, object: nil, queue: .main
    ) { [weak self] note in
      if let window = note.object as? UIWindow,
        window.rootViewController is FlutterViewController
      {
        self?.window = window
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
