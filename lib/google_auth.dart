import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';

class GoogleAuth {
  static bool _ready = false;

  static Future<({String email, String name, String photo})> signIn() async {
    final g = GoogleSignIn.instance;
    if (!_ready) {
      await g.initialize(serverClientId: GoogleConfig.webClientId);
      _ready = true;
    }
    final acc = await g.authenticate();
    return (email: acc.email.toLowerCase(), name: acc.displayName ?? '', photo: acc.photoUrl ?? '');
  }

  static Future<void> signOut() async {
    try {
      if (_ready) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
