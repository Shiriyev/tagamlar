import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/locate.dart';
import '../../l10n/app_localizations.dart';
import '../../models/city.dart';
import '../../models/localized_text.dart';
import '../../state/address_controller.dart';
import '../../state/auth_controller.dart';
import '../../state/cart_controller.dart';

/// Final auth step for new numbers: personal details + city + address.
class RegistrationScreen extends StatefulWidget {
  final String phone;
  const RegistrationScreen({super.key, required this.phone});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  String _city = 'ashgabat';

  static final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.yourDetails)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Text(widget.phone,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: scheme.outline)),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _firstName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.firstName),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.lastName),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'E-mail'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return l.requiredField;
                if (!_emailRe.hasMatch(v.trim())) return l.emailInvalid;
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _city,
              decoration: InputDecoration(labelText: l.chooseCity),
              items: [
                for (final c in cities)
                  DropdownMenuItem(
                      value: c.id, child: Text(c.name.of(lang))),
              ],
              onChanged: (v) => setState(() => _city = v ?? 'ashgabat'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              minLines: 1,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l.deliveryAddress,
                hintText: l.addressHint,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return l.requiredField;
                if (!looksLikeRealAddress(v)) return l.addressInvalid;
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(l.continueButton),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthController>();
    final addressCtrl = context.read<AddressController>();
    final cartCtrl = context.read<CartController>();

    await auth.register(UserProfile(
      phone: widget.phone,
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim(),
      city: _city,
      address: _address.text.trim(),
    ));
    await addressCtrl.setCity(_city);
    await addressCtrl.setAddress(_address.text.trim());
    cartCtrl.removeWhereCityIsNot(_city);
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
