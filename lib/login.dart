import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'data.dart';
import 'main.dart';
import 'phone_login.dart';
import 'portal.dart';
import 'theme.dart';
import 'wds.dart';

void goToLogin(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_login.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'اكتب اسم المستخدم وكلمة السر');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.login(_login.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
    } catch (e) {
      if (mounted) setState(() => _error = e is ApiException ? e.message : 'تعذّر الاتصال، تأكد من الإنترنت');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        const ServerBanner(),
        Expanded(
          child: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 24), children: [
          const SizedBox(height: 24),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (_, v, c) => Transform.scale(scale: v, child: c),
            // Long-press the logo for 2 seconds: hidden server settings (for the technical team).
            child: GestureDetector(
              onLongPress: () async {
                await editServerDialog(context);
                if (mounted) setState(() {});
              },
              child: Image.asset('assets/logo_full.png', height: 170),
            ),
          ),
          const SizedBox(height: 18),
          const Text('أهلاً بك في Hoot drug store',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('سجّل دخول بحساب صيدليتك لتبدأ الطلب',
              textAlign: TextAlign.center, style: TextStyle(color: HootColors.muted)),
          const SizedBox(height: 26),
          TextField(
            controller: _login,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'اسم المستخدم أو الإيميل',
              prefixIcon: Icon(Icons.person_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _hide,
            textDirection: TextDirection.ltr,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'كلمة السر',
              prefixIcon: const Icon(Icons.lock_rounded),
              suffixIcon: IconButton(
                icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _error == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: HootColors.danger, fontWeight: FontWeight.w700)),
                  ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                : const Text('دخول'),
          ),
          const SizedBox(height: 14),
          const SizedBox(height: 4),
          const Text('تحتاج مساعدة بالدخول؟ تواصل معنا',
              textAlign: TextAlign.center, style: TextStyle(color: HootColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _contact(
                const Icon(Icons.call_rounded, color: Colors.white, size: 20),
                'اتصال',
                HootColors.blue,
                () => launchUrl(Uri.parse('tel:$kSupportPhone')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _contact(
                const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 20),
                'واتساب',
                const Color(0xFF25D366),
                () => launchUrl(Uri.parse('https://wa.me/$kSupportWhatsapp'), mode: LaunchMode.externalApplication),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: HootColors.greenDark,
              side: const BorderSide(color: HootColors.greenDark),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _busy
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PhoneLoginScreen())),
            icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 20),
            label: const Text('الدخول برقم الهاتف (رمز على واتساب)', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          const WdsSignature(),
        ]),
          ),
        ),
      ]),
    );
  }

  Widget _contact(Widget icon, String label, Color color, VoidCallback onTap) => Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              icon,
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );
}
