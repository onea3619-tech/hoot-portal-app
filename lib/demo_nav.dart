// Demo mode only: opens a given screen from the page address, e.g. ?tab=2&cart=1
// or ?screen=invoice, so each screen can be captured for the training slides.
import 'package:flutter/material.dart';

import 'account_screens.dart';
import 'api.dart';
import 'data.dart';
import 'demo.dart';
import 'invoice_detail.dart';
import 'screens.dart';

Future<void> demoNavigate(BuildContext context) async {
  final q = demoParams;
  if (q['cart'] == '1') {
    final page = await api.cards(list: 'top');
    final items = page.items;
    if (items.isNotEmpty) cart.add(items[0], 10);
    if (items.length > 1) cart.add(items[1], 999);
    final offers = await api.cards(list: 'offer');
    if (offers.items.isNotEmpty) cart.add(offers.items[0], 5);
  }
  if (q['search'] != null) catalogQuery.value = q['search']!;
  final tab = int.tryParse(q['tab'] ?? '');
  if (tab != null) tabIndex.value = tab;
  if (!context.mounted) return;
  Widget? page;
  switch (q['screen']) {
    case 'invoices':
      page = const InvoicesScreen();
    case 'invoice':
      page = const InvoiceFullScreen(moveId: 7001);
    case 'requests':
      page = const RequestedItemsScreen();
    case 'returns':
      page = const ReturnsScreen();
    case 'newreturn':
      page = const NewReturnScreen(reasons: [('expiry', 'قرب انتهاء'), ('damaged', 'تالف'), ('wrong', 'صنف خطأ')]);
    case 'card':
      page = const CardScreen();
    case 'appointments':
      page = const AppointmentsScreen();
    case 'booking':
      page = const BookingScreen(typeId: 1, title: 'زيارة مندوب');
    case 'tickets':
      page = const TicketsScreen();
    case 'details':
      page = const DetailsScreen();
    case 'password':
      page = const PasswordScreen();
    case 'order':
    case 'order_sale':
    case 'order_done':
      final orders = await api.orders();
      final o = orders[q['screen'] == 'order' ? 0 : (q['screen'] == 'order_sale' ? 1 : 2)];
      page = OrderDetailScreen(order: o);
  }
  if (page != null && context.mounted) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page!));
  }
}
