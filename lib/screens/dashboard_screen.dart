import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import 'connect_api_screen.dart';
import 'login_screen.dart';
import 'language_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final p = await ApiService.getProfile();
      final s = await ApiService.getStats();
      setState(() {
        _profile = p;
        _stats = s;
      });
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _toggleTrading(bool val) async {
    if (val && _profile?['has_api'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.tr('dashboard.linkApi')),
          backgroundColor: const Color(0xFFEF4444)));
      return;
    }
    await ApiService.setTradingStatus(val);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('⚡ ${context.tr('appName')}',
            style: const TextStyle(
                color: Color(0xFF00D4AA), fontWeight: FontWeight.w900)),
        backgroundColor: const Color(0xFF111827),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Color(0xFF00D4AA)),
            tooltip: context.tr('dashboard.language'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
              );
            },
          ),
          IconButton(
              icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(
              icon: const Icon(Icons.logout),
              tooltip: context.tr('dashboard.logout'),
              onPressed: () async {
                await ApiService.logout();
                if (!mounted) return;
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()));
              }),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00D4AA)))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('👋 ${_profile?['username'] ?? ''}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    _profile?['subscription']?['is_active'] == true
                        ? '✅'
                        : '❌',
                    style: TextStyle(
                        color:
                            _profile?['subscription']?['is_active'] == true
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFEF4444),
                        fontSize: 13),
                  ),
                  const SizedBox(height: 24),

                  _card(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('dashboard.tradingStatus'),
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                            Text(
                              _profile?['is_trading'] == true
                                  ? '${context.tr('dashboard.active')} 🟢'
                                  : '${context.tr('dashboard.inactive')} 🔴',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: _profile?['is_trading'] == true
                                      ? const Color(0xFF22C55E)
                                      : const Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                        Switch(
                          value: _profile?['is_trading'] == true,
                          onChanged: _toggleTrading,
                          activeColor: const Color(0xFF00D4AA),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(children: [
                    Expanded(
                        child: _statCard(
                            context.tr('dashboard.myTrades'),
                            '${_stats?['total_trades'] ?? 0}',
                            const Color(0xFF00D4AA))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _statCard(
                            context.tr('dashboard.openTrades'),
                            '${_stats?['open_trades'] ?? 0}',
                            const Color(0xFFF59E0B))),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: _statCard(
                            context.tr('dashboard.totalPnl'),
                            '\$${_stats?['total_profit_usdt'] ?? 0}',
                            const Color(0xFF22C55E))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _statCard(
                            context.tr('dashboard.winRate'),
                            '${_stats?['win_rate'] ?? 0}%',
                            const Color(0xFF00D4AA))),
                  ]),
                  const SizedBox(height: 20),

                  if (_profile?['has_api'] != true)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.link),
                      label: Text(context.tr('dashboard.linkApi')),
                      onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ConnectApiScreen()));
                        _load();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF111827),
                        foregroundColor: const Color(0xFF00D4AA),
                        side: const BorderSide(color: Color(0xFF00D4AA)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1F2937)),
      ),
      child: child,
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1F2937)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
