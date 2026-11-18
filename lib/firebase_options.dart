import 'package:firebase_core/firebase_core.dart';

/// Android app config for Firebase project `unimeal-d2940`
/// (from google-services.json). Replace with 'YOUR_…' placeholders to fall
/// back to the built-in offline demo data.
/// Google sign-in. Paste the **Web client ID** from Firebase console →
/// Authentication → Sign-in method → Google → Web SDK configuration.
class GoogleConfig {
  static const webClientId = '510784715836-u9ucl2pkcto74ut7mhopld4tlkatheuo.apps.googleusercontent.com';
  static bool get configured => !webClientId.startsWith('YOUR_');
}

class FirebaseConfig {
  static const apiKey = 'AIzaSyD8tv8-JmcPIGaA2-SWN50oeiCQzNZeaws';
  static const appId = '1:510784715836:android:8c8994bc4e9a110050d739';
  static const messagingSenderId = '510784715836';
  static const projectId = 'unimeal-d2940';

  static bool get configured => !apiKey.startsWith('YOUR_') && !projectId.startsWith('YOUR_');

  static FirebaseOptions get options => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
      );
}
