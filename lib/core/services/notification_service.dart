/// Optional Firebase Cloud Messaging (FCM) notification service abstraction.
/// Configuration remains optional so the app runs cleanly without Firebase keys.
abstract class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> updateTopicPreference({
    required String topic,
    required bool enabled,
  });
}

class LocalNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {
    // Wire FirebaseMessaging.instance.getInitialMessage / onMessage here once
    // google-services.json / GoogleService-Info.plist are configured.
  }

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> updateTopicPreference({
    required String topic,
    required bool enabled,
  }) async {
    // Subscribe/unsubscribe FCM topic when configured.
  }
}
