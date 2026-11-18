import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';

import '../google_auth.dart';
import '../firebase_options.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(children: [
              Align(alignment: AlignmentDirectional.centerEnd, child: const LangToggle()),
              ListenableBuilder(
                listenable: app,
                builder: (_, __) => app.logoBytes == null
                    ? const SizedBox(height: 8)
                    : Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 10),
                        child: Image.memory(app.logoBytes!, height: 72, fit: BoxFit.contain, gaplessPlayback: true),
                      ),
              ),
              const Text("IT'S TIME FOR", style: TextStyle(fontSize: 15, letterSpacing: 1)),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                        color: C.accent, borderRadius: BorderRadius.circular(18)),
                    child: const Text('Unimeal',
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const Text('Campus', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: C.ink)),
                ],
              ),
              const Text('Café Experience',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1.2, color: C.ink)),
              // The hero takes whatever height is left, so the button never
              // gets pushed under the system navigation bar on small phones.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: ListenableBuilder(
                    listenable: app,
                    builder: (_, __) {
                      final bytes = app.splashBytes;
                      if (bytes != null) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(36),
                          child: Image.memory(bytes,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              gaplessPlayback: true),
                        );
                      }
                      return FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 320,
                          height: 320,
                          child: Stack(alignment: Alignment.center, children: [
                            Positioned(left: 8, bottom: 10, child: CupArt(const Color(0xFF7B4FD6), size: 120, tilt: -0.28)),
                            Positioned(right: 8, bottom: 14, child: CupArt(const Color(0xFFE0952B), size: 120, tilt: 0.26)),
                            const CupArt(Color(0xFF2E86DE), size: 190, tilt: -0.05),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const Text('Order from your campus cafeterias,\nskip the queue, pick up with a QR code.',
                  textAlign: TextAlign.center, style: TextStyle(color: C.ink, fontSize: 14.5, height: 1.4)),
              const SizedBox(height: 20),
              SwipeButton(
                label: 'Get Started',
                onDone: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

String userIdFor(String email) => email.replaceAll(RegExp(r'[^a-z0-9]'), '_');

class SignUpScreen extends StatefulWidget {
  /// Set when the student came from "Continue with Google" (email already verified).
  final String? gName, gEmail, gPhoto;
  const SignUpScreen({super.key, this.gName, this.gEmail, this.gPhoto});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  List<University> unis = [];
  University? uni;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.gEmail != null) {
      name.text = widget.gName ?? '';
      email.text = widget.gEmail!;
    }
    app.repo.universities().then((v) => mounted ? setState(() => unis = v.where((u) => u.active).toList()) : null);
  }

  Future<void> _google() async {
    if (!GoogleConfig.configured) {
      return toast(context, tr('Google sign-in is not set up yet'));
    }
    setState(() => busy = true);
    try {
      final g = await GoogleAuth.signIn();
      final existing = await app.repo.getUser(userIdFor(g.email));
      if (!mounted) return;
      if (existing != null) {
        await app.signIn(existing);
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }
      await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SignUpScreen(gName: g.name, gEmail: g.email, gPhoto: g.photo)));
    } catch (_) {
      if (mounted) toast(context, 'Google sign-in was cancelled or failed');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _pickUni() async {
    final r = await showModalBottomSheet<University>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(16), children: [
          const Text('Choose your university', style: h2),
          const SizedBox(height: 12),
          for (final u in unis)
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              leading: const CircleAvatar(
                  backgroundColor: C.surface, child: Icon(Icons.school_outlined, color: C.ink)),
              title: Text(u.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${u.cityTitle} · @${u.emailDomain}'),
              onTap: () => Navigator.pop(context, u),
            ),
        ]),
      ),
    );
    if (r != null) setState(() => uni = r);
  }

  Future<void> _submit() async {
    final n = name.text.trim(), p = phone.text.trim(), e = email.text.trim().toLowerCase();
    if (n.length < 2) return toast(context, 'Please enter your full name');
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(p)) return toast(context, 'Enter a valid phone number');
    if (uni == null) return toast(context, 'Choose your university');
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) return toast(context, 'Enter a valid email');
    if (widget.gEmail != null) {
      // Google already verified this email: no code needed.
      setState(() => busy = true);
      await app.signIn(AppUser(userIdFor(e), n, p, e, uni!.id, photoUrl: widget.gPhoto ?? ''));
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    setState(() => busy = true);
    try {
      final code = await app.repo.sendOtp(e);
      if (!mounted) return;
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => OtpScreen(
                  user: AppUser(userIdFor(e), n, p, e, uni!.id),
                  demoCode: code)));
    } catch (err) {
      if (mounted) toast(context, 'Could not send the code. Check your connection.');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            const Align(alignment: Alignment.centerLeft, child: RoundBack()),
            const SizedBox(height: 24),
            const Text('Create your\nstudent account', style: h1),
            const SizedBox(height: 8),
            const Text('Cafeterias are shown only for your own university.', style: small),
            const SizedBox(height: 20),
            if (widget.gEmail == null) ...[
              GestureDetector(
                onTap: busy ? null : _google,
                child: Container(
                  height: 58,
                  decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(40), border: Border.all(color: C.line)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('G',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF4285F4))),
                    const SizedBox(width: 12),
                    const Text('Continue with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              const Center(child: Text('or sign up with email', style: small)),
              const SizedBox(height: 14),
            ] else
              const SizedBox(height: 4),
            TextField(controller: name, textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: tr('Full name'), prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 12),
            TextField(controller: phone, keyboardType: TextInputType.phone,
                decoration: InputDecoration(hintText: tr('Phone number'), prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickUni,
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  const Icon(Icons.school_outlined, color: C.muted),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(uni?.title ?? tr('University'),
                          style: TextStyle(fontSize: 16, color: uni == null ? C.muted : C.ink))),
                  const Icon(Icons.keyboard_arrow_down, color: C.muted),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: email, enabled: widget.gEmail == null, keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                    hintText: tr('Email (Gmail or any email)'),
                    prefixIcon: const Icon(Icons.mail_outline))),
            const SizedBox(height: 28),
            SwipeButton(label: widget.gEmail == null ? 'Send code' : 'Continue', busy: busy, onDone: _submit),
          ]),
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  final AppUser user;
  final String demoCode;
  const OtpScreen({super.key, required this.user, required this.demoCode});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final ctl = TextEditingController();
  bool busy = false;
  late String demoCode = widget.demoCode;

  Future<void> _verify() async {
    if (ctl.text.length != 6) return toast(context, 'Enter the 6-digit code');
    setState(() => busy = true);
    final ok = await app.repo.verifyOtp(widget.user.email, ctl.text);
    if (!ok) {
      if (mounted) {
        setState(() => busy = false);
        toast(context, 'Wrong or expired code');
      }
      return;
    }
    await app.signIn(widget.user);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _resend() async {
    final c = await app.repo.sendOtp(widget.user.email);
    setState(() => demoCode = c);
    if (mounted) toast(context, 'A new code was sent');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            const Align(alignment: Alignment.centerLeft, child: RoundBack()),
            const SizedBox(height: 24),
            const Text('Verify your\nemail', style: h1),
            const SizedBox(height: 8),
            Text(trf('We sent a 6-digit code to {0}', [widget.user.email]), style: small),
            const SizedBox(height: 28),
            TextField(
              controller: ctl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 34, letterSpacing: 14, fontWeight: FontWeight.w700),
              decoration: InputDecoration(counterText: '', hintText: tr('••••••')),
            ),
            const SizedBox(height: 14),
            if (kTestMode)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .8),
                    borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  const Icon(Icons.science_outlined, color: C.accent),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(trf('Test build · your code is {0}', [demoCode]),
                          style: const TextStyle(fontWeight: FontWeight.w600))),
                  TextButton(onPressed: () => ctl.text = demoCode, child: const Text('Fill')),
                ]),
              ),
            const SizedBox(height: 6),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _resend, child: const Text('Resend code'))),
            const SizedBox(height: 16),
            SwipeButton(label: 'Verify', busy: busy, onDone: _verify),
          ]),
        ),
      ),
    );
  }
}
