import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/localized_text.dart';
import '../../models/menu_item.dart';
import '../../state/menu_controller.dart';
import 'add_item_screen.dart';

/// The owner's menu: add categories and dishes, toggle dishes on/off,
/// change prices. Ingredients are never shown here — they are for the
/// customer app only.
class MenuTab extends StatelessWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final menu = context.watch<OwnerMenuController>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.navMenu)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          for (final category in menu.categories) ...[
            _CategoryHeader(categoryKey: category),
            for (final item in menu.itemsInCategory(category))
              _MenuRow(item: item),
            if (menu.itemsInCategory(category).isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Text(
                  l.categoryEmpty,
                  style: TextStyle(color: scheme.outline, fontSize: 13),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: Text(l.addCategory),
              onPressed: () => _addCategory(context, lang),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCategory(BuildContext context, String lang) async {
    final menu = context.read<OwnerMenuController>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CategoryNameDialog(),
    );
    if (name == null) return;
    await menu.addCategory(name);
  }
}

/// Category title with its own "add dish" button (and delete, for the
/// owner's own categories).
class _CategoryHeader extends StatelessWidget {
  final String categoryKey;
  const _CategoryHeader({required this.categoryKey});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final menu = context.watch<OwnerMenuController>();
    final scheme = Theme.of(context).colorScheme;
    final label = menu.categoryLabel(categoryKey, lang);
    final custom = menu.isCustomCategory(categoryKey);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (custom)
            IconButton(
              tooltip: l.deleteCategory,
              icon: Icon(Icons.delete_outline, color: scheme.outline),
              onPressed: () => _confirmDeleteCategory(context, label),
            ),
          IconButton.filledTonal(
            tooltip: l.addItem,
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddItemScreen(
                  categoryKey: categoryKey,
                  categoryLabel: label,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteCategory(
      BuildContext context, String label) async {
    final l = AppLocalizations.of(context);
    final menu = context.read<OwnerMenuController>();
    final count = menu.itemsInCategory(categoryKey).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteCategory),
        content: Text(count == 0
            ? l.deleteCategoryConfirm(label)
            : l.deleteCategoryWithItems(label, count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await menu.removeCategory(categoryKey);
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
    final custom = menu.isCustomItem(item.id);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Opacity(
            opacity: available ? 1 : 0.4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 48,
                height: 48,
                child: _thumbnail(scheme),
              ),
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
          if (custom)
            IconButton(
              tooltip: l.delete,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.delete_outline, color: scheme.outline),
              onPressed: () => _confirmDelete(context),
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

  Widget _thumbnail(ColorScheme scheme) {
    final photo = item.photoUrl;
    if (photo != null && photo.startsWith('data:image')) {
      try {
        return Image.memory(base64Decode(photo.split(',').last),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _emojiBox(scheme));
      } catch (_) {
        // Corrupt image data — fall through.
      }
    }
    final path = item.imagePath;
    if (path != null) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _emojiBox(scheme),
      );
    }
    return _emojiBox(scheme);
  }

  Widget _emojiBox(ColorScheme scheme) => Container(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        alignment: Alignment.center,
        child: Text(item.emoji, style: const TextStyle(fontSize: 26)),
      );

  Future<void> _confirmDelete(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final menu = context.read<OwnerMenuController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.delete),
        content: Text(l.deleteItemConfirm(item.name.of(lang))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await menu.removeItem(item.id);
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

/// Asks for a new category name. Pops with the trimmed name, or null.
class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog();

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _controller = TextEditingController();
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
      title: Text(l.addCategory),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l.categoryNameLabel,
            hintText: l.categoryNameHint,
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l.requiredField : null,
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
