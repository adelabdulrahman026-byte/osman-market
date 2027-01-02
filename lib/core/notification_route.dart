import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../merchant/invoice_doc.dart';
import '../pages/ask_osman_page.dart';
import '../pages/categories_page.dart';
import '../pages/offers_page.dart';
import '../pages/product_page.dart';
import '../state/app_state.dart';

/// Where a notification opens. The shop picks a destination per notification
/// (merchant_send_notification), and this is the customer side of that choice:
/// one place that knows how to open every one of them, used by the
/// notifications list and by a tapped push.
///
/// Nothing here can fail into a blank screen: a destination that no longer
/// exists falls back to the home screen, which is the same rule the server
/// follows when a product is deleted before the send.
Future<void> openNotificationDestination(
  BuildContext context,
  AppState state, {
  String? kind,
  String? id,
  String? link,
}) async {
  final target = (kind ?? 'home').trim().toLowerCase();

  switch (target) {
    case 'product':
      final product = state.productForId(id);
      if (product == null) {
        _goHome(context, state);
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductPage(product: product)),
      );
      return;

    case 'category':
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CategoriesPage()),
      );
      return;

    case 'offer':
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OffersPage()),
      );
      return;

    case 'wallet':
    case 'pay':
      // Points, wallet money and anything else about the balance lands on
      // Osman Pay: the customer sees the number the notification just named.
      Navigator.of(context).popUntil((route) => route.isFirst);
      state.selectTab(4);
      return;

    case 'invoice':
      // فاتورة الطلب اللي المحل بعتها. لو الطلب لسه في الذاكرة بيفتح الفاتورة
      // على طول، ولو لأ بيروح للطلبات زي أي إشعار مالوش وجهة موجودة.
      final order = state.orders.where((o) => o.id == (id ?? '')).firstOrNull;
      if (order == null) {
        _goHome(context, state);
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => InvoiceDocPage(order: order, customer: true)),
      );
      return;

    case 'chat':
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AskOsmanPage()),
      );
      return;

    case 'link':
      final uri = Uri.tryParse((link ?? '').trim());
      final real = uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.trim().isNotEmpty;
      if (!real) {
        _goHome(context, state);
        return;
      }
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) _goHome(context, state);
      return;

    default:
      _goHome(context, state);
      return;
  }
}

/// Back to the shop, with nothing left open on top of it.
void _goHome(BuildContext context, AppState state) {
  Navigator.of(context).popUntil((route) => route.isFirst);
  state.selectTab(0);
}

/// The destination inside a push payload, when there is one. A push about an
/// order carries `order_id` and no destination, and is handled as before.
({String? kind, String? id, String? link}) destinationFromPush(
    Map<String, dynamic> data) {
  String? value(String key) {
    final raw = data[key]?.toString().trim() ?? '';
    return raw.isEmpty ? null : raw;
  }

  return (
    kind: value('destination_kind'),
    id: value('destination_id'),
    link: value('link_url') ?? value('link'),
  );
}
