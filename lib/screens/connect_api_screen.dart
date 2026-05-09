import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import 'welcome_screen.dart';

class ConnectApiScreen extends StatefulWidget {
  final bool fromRegister;

  const ConnectApiScreen({super.key, this.fromRegister = false});

  @override
  State<ConnectApiScreen> createState() => _ConnectApiScreenState();
}

class _ConnectApiScreenState extends State<ConnectApiScreen> {
  final _key = TextEditingController();
  final _secret = TextEditingController();
  bool _loading = false;
  bool _ipConfirmed = false;
  bool _withdrawClosed = false;
  String? _error;
  bool _success = false;

  Future<void> _save() async {
    setState(() => _error = null);

    if (!_ipConfirmed) {
      setState(() => _error = context.tr('api.errorIpRequired'));
      return;
    }
    if (!_withdrawClosed) {
      setState(() => _error = context.tr('api.errorWithdrawRequired'));
      return;
    }
    if (_key.text.trim().length < 10 || _secret.text.trim().length < 10) {
      setState(() => _error = context.tr('api.errorKeysInvalid'));
      return;
    }

    setState(() => _loading = true);
    try {
      final r = await ApiService.saveApiKeys(
          _key.text.trim(), _secret.text.trim());
      if (r.containsKey('message') || r.containsKey('success')) {
        setState(() => _success = true);
        await Future.delayed(const Duration(milliseconds: 1200));
        if (!mounted) return;
        if (widget.fromRegister) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          );
        } else {
          Navigator.pop(context, true);
        }
      } else {
        setState(() => _error =
            r['detail']?.toString() ?? context.tr('api.errorSaveFailed'));
      }
    } catch (e) {
      setState(() => _error = context.tr('register.errorConnection'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _copyIp() {
    Clipboard.setData(const ClipboardData(text: ApiService.serverIp));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('api.ipCopiedSuccess')),
        backgroundColor: const Color(0xFF00D4AA),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('api.title'),
            style: const TextStyle(
                color: Color(0xFF00D4AA), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF00D4AA)),
        automaticallyImplyLeading: !widget.fromRegister,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildIpWhitelistSection(context),
            const SizedBox(height: 16),
            _buildCheckbox(
              value: _ipConfirmed,
              onChanged: (v) => setState(() => _ipConfirmed = v ?? false),
              title: context.tr('api.checkIpTitle'),
              subtitle: context.tr('api.checkIpSubtitle',
                  params: {'ip': ApiService.serverIp}),
            ),
            const SizedBox(height: 10),
            _buildCheckbox(
              value: _withdrawClosed,
              onChanged: (v) => setState(() => _withdrawClosed = v ?? false),
              title: context.tr('api.checkWithdrawTitle'),
              subtitle: context.tr('api.checkWithdrawSubtitle'),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A0A0A),
                  border: Border.all(color: const Color(0xFFEF4444)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFEF4444))),
              ),
            if (_success)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1A0F),
                  border: Border.all(color: const Color(0xFF22C55E)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(context.tr('api.successSaved'),
                          style: const TextStyle(color: Color(0xFF22C55E))),
                    ),
                  ],
                ),
              ),
            _label(context.tr('api.apiKey')),
            TextField(
              controller: _key,
              style: const TextStyle(
                  color: Colors.white, fontFamily: 'monospace', fontSize: 13),
              textDirection: TextDirection.ltr,
              decoration: _inputDecoration(context.tr('api.apiKeyHint')),
            ),
            const SizedBox(height: 14),
            _label(context.tr('api.apiSecret')),
            TextField(
              controller: _secret,
              obscureText: true,
              style: const TextStyle(
                  color: Colors.white, fontFamily: 'monospace', fontSize: 13),
              textDirection: TextDirection.ltr,
              decoration: _inputDecoration(context.tr('api.apiSecretHint')),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_loading || _success) ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4AA),
                foregroundColor: Colors.black,
                disabledBackgroundColor: const Color(0xFF1F2937),
                padding: const EdgeInsets.symmetric(vertical: 15),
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
                  : Text(
                      widget.fromRegister
                          ? context.tr('api.saveAndContinue')
                          : context.tr('api.saveButton'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                context.tr('api.encryptionNote'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF6B7280), fontSize: 12),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildIpWhitelistSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF59E0B).withValues(alpha: 0.08),
            const Color(0xFFEF4444).withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.security, color: Color(0xFFF59E0B), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('api.ipWhitelistTitle'),
                  style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontWeight: FontWeight.w900,
                      fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('api.ipWhitelistDesc'),
            style: const TextStyle(color: Color(0xFFE5E7EB), fontSize: 13),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _copyIp,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.copy,
                      color: Color(0xFFFFD700), size: 18),
                  const SizedBox(width: 10),
                  const Text(
                    ApiService.serverIp,
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontFamily: 'monospace',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StepLine(num: '1', text: context.tr('api.step1')),
                _StepLine(num: '2', text: context.tr('api.step2')),
                _StepLine(num: '3', text: context.tr('api.step3')),
                _StepLine(num: '4', text: context.tr('api.step4')),
                _StepLine(
                    num: '5',
                    text: context.tr('api.step5'),
                    color: const Color(0xFF22C55E)),
                _StepLine(
                    num: '6',
                    text: context.tr('api.step6'),
                    color: const Color(0xFFEF4444)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String title,
    required String subtitle,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: value
              ? const Color(0xFF00D4AA).withValues(alpha: 0.08)
              : const Color(0xFF111827),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value
                ? const Color(0xFF00D4AA).withValues(alpha: 0.5)
                : const Color(0xFF1F2937),
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF00D4AA),
              checkColor: Colors.black,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Color(0xFF6B7280), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF374151)),
        filled: true,
        fillColor: const Color(0xFF111827),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
      );
}

class _StepLine extends StatelessWidget {
  final String num;
  final String text;
  final Color? color;
  const _StepLine({required this.num, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$num.',
              style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  color: color ?? const Color(0xFFD1D5DB), fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
