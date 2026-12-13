import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

/// Pantalla de bloqueo con PIN o biometria.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  String? _error;
  bool _triedBiometric = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_triedBiometric) return;
    _triedBiometric = true;
    final settings = context.read<SettingsProvider>().settings;
    if (settings.lockType == LockType.biometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _biometric());
    }
  }

  Future<void> _biometric() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.authenticateBiometric();
    if (ok) auth.unlock();
  }

  void _tap(String digit) async {
    if (_pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length >= 4) {
      final auth = context.read<AuthProvider>();
      if (await auth.verifyPin(_pin)) {
        auth.unlock();
      } else if (_pin.length == 6) {
        setState(() {
          _error = context.tr('wrong_pin');
          _pin = '';
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final usePin = settings.lockType == LockType.pin || !auth.biometricAvailable;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const Icon(Icons.lock_rounded, size: 56),
            const SizedBox(height: 20),
            Text(context.tr('unlock'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            if (usePin) ...[
              const SizedBox(height: 8),
              Text(context.tr('enter_pin')),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  6,
                  (i) => Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).hintColor.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Color(0xFFFF3B30))),
              ],
            ],
            const Spacer(),
            if (usePin) _keypad(),
            if (auth.biometricAvailable && settings.lockType != LockType.pin)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: TextButton.icon(
                  onPressed: _biometric,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: Text(context.tr('biometric')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _keypad() {
    Widget key(String label, {VoidCallback? onTap, IconData? icon}) => Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: 72,
            height: 72,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(shape: const CircleBorder()),
              child: icon != null
                  ? Icon(icon)
                  : Text(label,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w600)),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          for (final row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (final d in row) key(d, onTap: () => _tap(d))],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              key('', onTap: null),
              key('0', onTap: () => _tap('0')),
              key('', icon: Icons.backspace_rounded, onTap: _backspace),
            ],
          ),
        ],
      ),
    );
  }
}
