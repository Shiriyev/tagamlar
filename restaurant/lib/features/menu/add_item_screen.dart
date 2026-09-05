import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/menu_controller.dart';

/// Form for adding a dish/drink to one category: photo, name, price and
/// ingredients. Ingredients are stored here but only ever shown to
/// customers in the ordering app.
class AddItemScreen extends StatefulWidget {
  final String categoryKey;
  final String categoryLabel;

  const AddItemScreen({
    super.key,
    required this.categoryKey,
    required this.categoryLabel,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _ingredients = TextEditingController();
  File? _photo;
  bool _photoTouched = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final missingPhoto = _photoTouched && _photo == null;

    return Scaffold(
      appBar: AppBar(title: Text('${l.addItem} · ${widget.categoryLabel}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: _saving ? null : _pickPhoto,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: missingPhoto ? scheme.error : scheme.outlineVariant,
                    width: missingPhoto ? 2 : 1,
                  ),
                  image: _photo == null
                      ? null
                      : DecorationImage(
                          image: FileImage(_photo!), fit: BoxFit.cover),
                ),
                child: _photo != null
                    ? null
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 40, color: scheme.outline),
                          const SizedBox(height: 8),
                          Text(l.addPhoto,
                              style: TextStyle(color: scheme.outline)),
                        ],
                      ),
              ),
            ),
            if (missingPhoto)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(l.photoRequired,
                    style: TextStyle(color: scheme.error, fontSize: 12)),
              ),
            if (_photo != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: _saving ? null : _pickPhoto,
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(l.changePhoto),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.itemName),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.requiredField : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              decoration: InputDecoration(
                labelText: l.itemPrice,
                suffixText: 'TMT',
              ),
              validator: (v) {
                final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                if (parsed == null || parsed <= 0) return l.requiredField;
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredients,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.ingredients,
                hintText: l.ingredientsHint,
                helperText: l.ingredientsNote,
                helperMaxLines: 2,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.requiredField : null,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final l = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.takePhoto),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.fromGallery),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 600,
        imageQuality: 60,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _photo = File(picked.path);
        _photoTouched = true;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.photoFailed)));
    }
  }

  Future<void> _save() async {
    setState(() => _photoTouched = true);
    final formOk = _formKey.currentState!.validate();
    if (!formOk || _photo == null) return;

    setState(() => _saving = true);
    await context.read<OwnerMenuController>().addItem(
          category: widget.categoryKey,
          categoryLabel: widget.categoryLabel,
          name: _name.text,
          ingredients: _ingredients.text,
          price: double.parse(_price.text.replaceAll(',', '.')),
          photo: _photo!,
        );
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}
