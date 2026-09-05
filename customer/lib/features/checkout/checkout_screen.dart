import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/locate.dart';
import '../../core/phone.dart';
import '../../l10n/app_localizations.dart';
import '../../models/city.dart';
import '../../models/localized_text.dart';
import '../../state/address_controller.dart';
import '../../state/auth_controller.dart';
import '../../state/cart_controller.dart';
import '../../state/orders_controller.dart';
import '../orders/order_status_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final String restaurantId;
  const CheckoutScreen({super.key, required this.restaurantId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  bool _locating = false;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with the saved address and the signed-in user's phone.
    _address.text = context.read<AddressController>().address ?? '';
    _phone.text = context.read<AuthController>().current?.phone ?? '';
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final cart = context.watch<CartController>().cartFor(widget.restaurantId);

    if (cart == null) {
      // Cart was checked out or emptied — nothing to do here.
      return Scaffold(appBar: AppBar(title: Text(l.checkout)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.checkout)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle(context, l.deliveryAddress),
            TextFormField(
              controller: _address,
              minLines: 1,
              maxLines: 2,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(hintText: l.addressHint),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return l.requiredField;
                if (!looksLikeRealAddress(v)) return l.addressInvalid;
                return null;
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: _locating ? null : _useMyLocation,
                icon: _locating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location, size: 18),
                label: Text(l.useMyLocation),
              ),
            ),
            const SizedBox(height: 12),
            _sectionTitle(context, l.phone),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')),
                LengthLimitingTextInputFormatter(15),
              ],
              decoration: const InputDecoration(
                hintText: '+993 6X XX XX XX',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return l.requiredField;
                if (!isValidFullPhone(v)) return l.phoneInvalid;
                return null;
              },
            ),
            const SizedBox(height: 12),
            _sectionTitle(context, l.courierNote),
            TextFormField(
              controller: _note,
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            _sectionTitle(context, l.payment),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.primary, width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: Icon(Icons.payments_outlined, color: scheme.primary),
                title: Text(l.cashOnDelivery),
                trailing: Icon(Icons.check_circle, color: scheme.primary),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle(context, l.orderSummary),
            for (final line in cart.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text('${line.quantity}×  '),
                    Expanded(child: Text(line.item.name.of(lang))),
                    Text(l.priceTmt(formatAmount(line.lineTotal))),
                  ],
                ),
              ),
            const Divider(height: 20),
            _summaryRow(l.subtotal, l.priceTmt(formatAmount(cart.subtotal))),
            _summaryRow(
              l.delivery,
              cart.deliveryFee == 0
                  ? l.free
                  : l.priceTmt(formatAmount(cart.deliveryFee)),
            ),
            const SizedBox(height: 6),
            _summaryRow(l.total, l.priceTmt(formatAmount(cart.total)),
                bold: true),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: (cart.items.isEmpty || _placing) ? null : _placeOrder,
          child:
              Text('${l.placeOrder} · ${l.priceTmt(formatAmount(cart.total))}'),
        ),
      ),
    );
  }

  Future<void> _useMyLocation() async {
    final l = AppLocalizations.of(context);
    setState(() => _locating = true);
    final outcome = await resolveCurrentAddress();
    if (!mounted) return;
    setState(() => _locating = false);
    if (outcome.address != null) {
      _address.text = outcome.address!;
    } else {
      _snack(outcome.error == LocateError.denied
          ? l.locationDenied
          : l.locationFailed);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final orders = context.read<OrdersController>();
    final cartCtrl = context.read<CartController>();
    final addressCtrl = context.read<AddressController>();
    final auth = context.read<AuthController>();
    final cart = cartCtrl.cartFor(widget.restaurantId);
    if (cart == null) return;
    final lang = context.lang;

    // Orders carry the city so couriers see it (Turkmen name as canonical).
    final cityLabel = cityById(addressCtrl.city).name.tk;

    setState(() => _placing = true);
    final order = await orders.placeOrder(
      lang: lang,
      restaurantId: cart.restaurant.id,
      restaurantName: cart.restaurant.name,
      cartLines: cart.lines,
      deliveryFee: cart.deliveryFee,
      address: '$cityLabel, ${_address.text.trim()}',
      phone: _phone.text.trim(),
      note: _note.text.trim(),
      customerName: auth.current?.fullName ?? '',
      city: addressCtrl.city,
    );
    if (!mounted) return;
    setState(() => _placing = false);

    if (order == null) {
      // Could not reach the backend — keep the cart so nothing is lost.
      messenger.showSnackBar(SnackBar(content: Text(l.orderFailed)));
      return;
    }

    cartCtrl.removeCart(widget.restaurantId);
    // Remember this address as the default for next time.
    addressCtrl.setAddress(_address.text);
    orders.watchFor(_phone.text.trim());

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => OrderStatusScreen(orderId: order.id)),
      (route) => route.isFirst,
    );
  }

  Widget _sectionTitle(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 17 : 15,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
