import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/localized_text.dart';
import '../../models/menu_item.dart';
import '../../state/menu_controller.dart';

/// The owner's menu: toggle dishes on/off and change prices.
class MenuTab extends StatelessWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final menu = context.watch<OwnerMenuController>();

    return Scaffold(
      appBar: AppBar(title: Text(l.navMenu)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          for (final category in menu.categories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
              child: Text(
                categoryName(category).of(lang),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            for (final item in menu.itemsInCategory(category))
              _MenuRow(item: item),
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final MenuItem item;
  const _MenuRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final menu = context.watch<OwnerMenuController>();
    final scheme = Theme.of(context).colorScheme;
    final available = menu.isAvailable(item.id);
    final price = menu.priceOf(item);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Opacity(
            opacity: available ? 1 : 0.4,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child:
                  Text(item.emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name.of(lang),
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: available ? null : scheme.outline,
                    decoration: available ? null : TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: () => _editPrice(context, price),
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.priceTmt(formatAmount(price)),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: scheme.primary),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.edit, size: 14, color: scheme.outline),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: available,
            onChanged: (v) =>
                context.read<OwnerMenuController>().setAvailable(item.id, v),
          ),
        ],
      ),
    );
  }

  Future<void> _editPrice(BuildContext context, double current) async {
    final lang = context.lang;
    final menuCtrl = context.read<OwnerMenuController>();

    final value = await showDialog<double>(
      context: context,
      builder: (_) => _PriceDialog(
        title: item.name.of(lang),
        initial: current,
      ),
    );
    if (value != null) await menuCtrl.setPrice(item.id, value);
  }
}

/// Owns its text controller so it is disposed with the dialog's own
/// lifecycle (disposing from the caller crashed during the close animation).
/// Pops with the new price, or null on cancel.
class _PriceDialog extends StatefulWidget {
  final String title;
  final double initial;
  const _PriceDialog({required this.title, required this.initial});

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: formatAmount(widget.initial));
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
      title: Text('${l.editPrice} — ${widget.title}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          decoration: const InputDecoration(suffixText: 'TMT'),
          validator: (v) {
            final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
            if (parsed == null || parsed <= 0) return l.requiredField;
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
              Navigator.of(context)
                  .pop(double.parse(_controller.text.replaceAll(',', '.')));
            }
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
