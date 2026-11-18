import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'repo.dart';
import 'screens/auth.dart';
import 'screens/home.dart';
import 'models.dart' show uiLang;
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Repo repo = DemoRepo();
  if (FirebaseConfig.configured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
      repo = FirestoreRepo();
    } catch (_) {
      repo = DemoRepo();
    }
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  ));
  await app.init(repo);
  runApp(const UnimealApp());
}

class UnimealApp extends StatelessWidget {
  const UnimealApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => MaterialApp(
        key: ValueKey(uiLang),
        title: 'Unimeal',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Right-to-left layout when the app language is Arabic.
        // RTL for Arabic, and keep every screen above the Android system
        // navigation bar (3-button or gesture) so nothing overlaps it.
        builder: (context, child) => Directionality(
          textDirection: uiLang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: ColoredBox(
            color: Colors.white,
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              child: child!,
            ),
          ),
        ),
        home: ListenableBuilder(
          listenable: app,
          builder: (_, __) => app.user == null ? const WelcomeScreen() : const Shell(),
        ),
      ));
}
