import 'package:firebase_core/firebase_core.dart';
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
        builder: (context, child) => Directionality(
          textDirection: uiLang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: ListenableBuilder(
          listenable: app,
          builder: (_, __) => app.user == null ? const WelcomeScreen() : const Shell(),
        ),
      ));
}
