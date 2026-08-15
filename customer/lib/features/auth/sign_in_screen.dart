import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/phone.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'verify_screen.dart';

/// First auth step: enter a phone number (+993, or +36 for testing).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _digits = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _prefix = '+993';

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 48),
              const Center(child: Text('🍽️', style: TextStyle(fontSize: 64))),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  l.appName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brand,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(l.signInSubtitle,
                    style: TextStyle(color: scheme.outline)),
              ),
              const SizedBox(height: 32),
              Center(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: '+993', label: Text('🇹🇲 +993')),
                    ButtonSegment(value: '+36', label: Text('🇭🇺 +36')),
                  ],
                  selected: {_prefix},
                  onSelectionChanged: (s) =>
                      setState(() => _prefix = s.first),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _digits,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(nationalLength(_prefix)),
                ],
                decoration: InputDecoration(
                  prefixText: '$_prefix ',
                  hintText: _prefix == '+993' ? '6X XX XX XX' : '30 XXX XXXX',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l.requiredField;
                  if (!isValidNationalNumber(_prefix, v.trim())) {
                    return l.phoneInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _continue,
                child: Text(l.continueButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final phone = '$_prefix ${_digits.text.trim()}';
    // Demo verification code; a real SMS will be sent once Firebase is in.
    final code = (1000 + Random().nextInt(9000)).toString();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifyScreen(phone: phone, code: code),
      ),
    );
  }
}
