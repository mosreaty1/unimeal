import 'package:firebase_core/firebase_core.dart';

/// Fill these from your Firebase console (Project settings → Your apps →
/// Android) and the app switches from Demo mode to Cloud Firestore.
/// Leave the placeholders and the app runs on built-in demo data.
class FirebaseConfig {
  static const apiKey = 'YOUR_API_KEY';
  static const appId = 'YOUR_APP_ID';
  static const messagingSenderId = 'YOUR_SENDER_ID';
  static const projectId = 'YOUR_PROJECT_ID';

  static bool get configured => !apiKey.startsWith('YOUR_') && !projectId.startsWith('YOUR_');

  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
      );
}
