import 'package:flutter/material.dart';

import '../core/locate.dart';
import '../l10n/app_localizations.dart';

/// Dialog for typing a street address. Owns its text controller so it is
/// disposed with the dialog's own lifecycle (disposing it from the caller
/// crashed while the close animation was still running).
/// Pops with the validated address string, or null on cancel.
class AddressInputDialog extends StatefulWidget {
  final String initial;
  const AddressInputDialog({super.key, this.initial = ''});

  @override
  State<AddressInputDialog> createState() => _AddressInputDialogState();
}

class _AddressInputDialogState extends State<AddressInputDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.deliveryAddress),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(hintText: l.addressHint),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return l.requiredField;
            if (!looksLikeRealAddress(v)) return l.addressInvalid;
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
