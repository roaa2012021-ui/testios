import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import 'connect_api_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false;
  bool _obscurePass = true;
  bool _obscurePass2 = true;
  String? _error;

  bool _validate() {
    final u = _user.text.trim();
    final e = _email.text.trim();
    final p = _pass.text.trim();
    final p2 = _pass2.text.trim();

    if (u.length < 3) {
      setState(() => _error = context.tr('register.errorUsernameShort'));
      return false;
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(u)) {
      setState(() => _error = context.tr('register.errorUsernameInvalid'));
      return false;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      setState(() => _error = context.tr('register.errorEmailInvalid'));
      return false;
    }
    if (p.length < 6) {
      setState(() => _error = context.tr('register.errorPasswordShort'));
      return false;
    }
    if (p != p2) {
      setState(() => _error = context.tr('register.errorPasswordsMismatch'));
      return false;
    }
    return true;
  }

  Future<void> _register() async {
    setState(() => _error = null);
    if (!_validate()) return;

    final navigator = Navigator.of(context);
    final errRegister = context.tr('register.errorRegister');
    final errConnection = context.tr('register.errorConnection');

    setState(() => _loading = true);
    try {
      final r = await ApiService.register(
        username: _user.text.trim(),
        email: _email.text.trim(),
        password: _pass.text.trim(),
      );

      final code = r['_status_code'] ?? 0;
      if (code == 200 || code == 201) {
        if (r['access_token'] == null) {
          await ApiService.login(_user.text.trim(), _pass.text.trim());
        }
        if (!mounted) return;
        navigator.pushReplacement(
          MaterialPageRoute(
              builder: (_) => const ConnectApiScreen(fromRegister: true)),
        );
      } else {
        final detail = r['detail'];
        String msg = errRegister;
        if (detail is String) {
          msg = detail;
        } else if (detail is List && detail.isNotEmpty) {
          msg = detail.first['msg']?.toString() ?? msg;
        }
        setState(() => _error = msg);
      }
    } catch (e) {
      setState(() => _error = errConnection);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF00D4AA)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('register.title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00D4AA),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('register.subtitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF6B7280), fontSize: 13),
              ),
              const SizedBox(height: 32),

              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0A0A),
                    border: Border.all(color: const Color(0xFFEF4444)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFEF4444)),
                  ),
                ),

              _label(context.tr('register.username')),
              _textField(_user, context.tr('register.usernameHint'), false,
                  false, (_) {}),
              const SizedBox(height: 14),

              _label(context.tr('register.email')),
              _textField(_email, context.tr('register.emailHint'), false,
                  false, (_) {},
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 14),

              _label(context.tr('register.password')),
              _textField(_pass, context.tr('register.passwordHint'),
                  _obscurePass, true,
                  (v) => setState(() => _obscurePass = v)),
              const SizedBox(height: 14),

              _label(context.tr('register.confirmPassword')),
              _textField(_pass2, context.tr('register.passwordHint'),
                  _obscurePass2, true,
                  (v) => setState(() => _obscurePass2 = v)),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _loading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D4AA),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.black),
                      )
                    : Text(context.tr('register.registerButton'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  context.tr('register.haveAccount'),
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
      );

  Widget _textField(
    TextEditingController ctrl,
    String hint,
    bool obscure,
    bool toggleable,
    Function(bool) onToggle, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF374151)),
        filled: true,
        fillColor: const Color(0xFF111827),
        suffixIcon: toggleable
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0xFF6B7280),
                  size: 20,
                ),
                onPressed: () => onToggle(!obscure),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1F2937)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1F2937)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF00D4AA)),
        ),
      ),
    );
  }
}
