import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/address_controller.dart';
import '../../state/auth_controller.dart';
import '../../state/cart_controller.dart';
import 'registration_screen.dart';

/// Second auth step: confirm the SMS code. In demo mode the code is shown
/// right on screen; Firebase phone auth will send a real SMS later.
class VerifyScreen extends StatefulWidget {
  final String phone;
  final String code;
  const VerifyScreen({super.key, required this.phone, required this.code});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.verifyNumber)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Text(widget.phone,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.sms_outlined),
                const SizedBox(width: 10),
                Expanded(child: Text(l.demoCode(widget.code))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _input,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 12),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: InputDecoration(
              hintText: '····',
              errorText: _error,
            ),
            onChanged: (v) {
              if (_error != null) setState(() => _error = null);
              if (v.length == 4) _verify();
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _verify,
            child: Text(l.continueButton),
          ),
        ],
      ),
    );
  }

  Future<void> _verify() async {
    final l = AppLocalizations.of(context);
    if (_input.text != widget.code) {
      setState(() => _error = l.wrongCode);
      return;
    }
    final auth = context.read<AuthController>();
    if (auth.isKnown(widget.phone)) {
      // Returning user on this device: restore their profile and go home.
      final addressCtrl = context.read<AddressController>();
      final cartCtrl = context.read<CartController>();
      await auth.signIn(widget.phone);
      final user = auth.current!;
      await addressCtrl.setCity(user.city);
      await addressCtrl.setAddress(user.address);
      cartCtrl.removeWhereCityIsNot(user.city);
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (_) => RegistrationScreen(phone: widget.phone)),
      );
    }
  }
}
