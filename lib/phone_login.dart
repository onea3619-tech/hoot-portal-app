import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'api.dart';
import 'main.dart';
import 'portal.dart';
import 'theme.dart';
import 'wds.dart';

/// Login with the phone number on the pharmacy card and a 6-digit code sent
/// on WhatsApp (server side: module hoot_app_login, /hoot_app/otp/*).
class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  static const _resendSeconds = 60;

  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _codeFocus = FocusNode();

  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  String? _info;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  /// 07xxxxxxxx, 7xxxxxxxx, 9627xxxxxxxx or +9627xxxxxxxx (spaces allowed).
  static String? _normalize(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('962')) d = '0${d.substring(3)}';
    if (d.length == 9 && d.startsWith('7')) d = '0$d';
    return RegExp(r'^07[789][0-9]{7}$').hasMatch(d) ? d : null;
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _wait = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  Future<void> _send() async {
    final phone = _normalize(_phone.text);
    if (phone == null) {
      setState(() => _error = 'اكتب رقم موبايل أردني صحيح، مثل 0791234567');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await api.requestOtp(phone);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _info = 'إذا الرقم مسجّل عنا، رح يوصلك رمز من 6 أرقام على واتساب خلال لحظات.';
      });
      _startTimer();
      _codeFocus.requestFocus();
    } catch (e) {
      if (mounted) setState(() => _error = e is ApiException ? e.message : 'تعذّر الاتصال، تأكد من الإنترنت');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final phone = _normalize(_phone.text);
    final code = _code.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone == null || code.length != 6) {
      setState(() => _error = 'اكتب الرمز كامل (6 أرقام)');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.verifyOtp(phone, code);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const Shell()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is ApiException ? e.message : 'تعذّر الاتصال، تأكد من الإنترنت';
          _code.clear();
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _changeNumber() {
    _timer?.cancel();
    setState(() {
      _codeSent = false;
      _wait = 0;
      _error = null;
      _info = null;
      _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, title: const Text('الدخول برقم الهاتف')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
          if (AppConfig.isTest) const Padding(padding: EdgeInsets.only(bottom: 8), child: ServerBanner()),
          Image.asset('assets/logo_full.png', height: 120),
          const SizedBox(height: 14),
          Text(
            _codeSent ? 'اكتب الرمز اللي وصلك على واتساب' : 'اكتب رقم الموبايل المسجّل على بطاقة صيدليتك',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _phone,
            enabled: !_codeSent && !_busy,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')), LengthLimitingTextInputFormatter(16)],
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(
              labelText: 'رقم الموبايل',
              hintText: '07XXXXXXXX',
              prefixIcon: Icon(Icons.phone_iphone_rounded),
            ),
          ),
          if (_codeSent) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              focusNode: _codeFocus,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              style: const TextStyle(fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.w900),
              onChanged: (v) {
                if (v.length == 6 && !_busy) _verify();
              },
              decoration: const InputDecoration(labelText: 'رمز الدخول', hintText: '------'),
            ),
          ],
          if (_info != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: HootColors.green.withOpacity(0.14), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const FaIcon(FontAwesomeIcons.whatsapp, color: HootColors.greenDark, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(_info!, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
              ]),
            ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: HootColors.danger, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : (_codeSent ? _verify : _send),
            child: _busy
                ? const SizedBox(
                    width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                : Text(_codeSent ? 'دخول' : 'أرسل الرمز على واتساب'),
          ),
          if (_codeSent) ...[
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              TextButton(onPressed: _busy ? null : _changeNumber, child: const Text('تغيير الرقم')),
              TextButton(
                onPressed: _busy || _wait > 0 ? null : _send,
                child: Text(_wait > 0 ? 'إعادة الإرسال بعد $_wait ث' : 'إعادة إرسال الرمز'),
              ),
            ]),
          ],
          const SizedBox(height: 16),
          const Text(
            'الرمز صالح 5 دقائق. إذا الرقم مش مسجّل أو تغيّر، تواصل مع المندوب أو الدعم.',
            textAlign: TextAlign.center,
            style: TextStyle(color: HootColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          const WdsSignature(),
        ]),
      ),
    );
  }
}
