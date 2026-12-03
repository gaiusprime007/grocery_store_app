import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/utils/format.dart';
import '../../../models/orders/order_detail_model.dart';
import '../../../models/orders/orders_model.dart';
import '../../../models/orders/payment_summary_model.dart';

/// Builds the customer's receipt for an order, as a PDF.
///
/// Everything on it is read from the order detail the backend returned — the
/// same record the screen shows — so a receipt can't quietly disagree with the
/// order it describes. Nothing is recomputed here.
class OrderReceipt {
  OrderReceipt._();

  /// Money, written for a PDF.
  ///
  /// The standard PDF fonts have no glyph for ₵ (U+20B5) — it silently drops
  /// out, leaving bare numbers on a receipt. The ISO code prints in any font
  /// and means the same thing, so the document says "GHS 30.00" where the app
  /// says "GH₵ 30.00".
  static String _money(num? amount) =>
      Format.money(amount).replaceAll('GH₵', 'GHS');

  static const _brand = PdfColor.fromInt(0xFF3EAB70);
  static const _brandDark = PdfColor.fromInt(0xFF1F7A3E);
  static const _ink = PdfColor.fromInt(0xFF1A1C1A);
  static const _muted = PdfColor.fromInt(0xFF6B7280);
  static const _line = PdfColor.fromInt(0xFFE3E7E4);

  /// Short order code, matching what both apps display.
  static String codeFor(OrdersModel order) {
    final clean = (order.id ?? '').replaceAll('-', '');
    if (clean.isEmpty) return 'ORD';
    return 'ORD-${clean.substring(0, clean.length.clamp(0, 6)).toUpperCase()}';
  }

  static String fileName(OrdersModel order) => 'Receipt-${codeFor(order)}.pdf';

  /// Renders the receipt. [detail] carries the payment summary and farms;
  /// [order] is the order itself.
  static Future<Uint8List> build({
    required OrdersModel order,
    required OrderDetail? detail,
  }) async {
    final doc = pw.Document(title: 'Receipt ${codeFor(order)}');

    // The logo sits behind the page as a watermark. A receipt that fails to
    // print because an asset is missing is worse than one without a logo, so
    // it degrades to nothing.
    pw.ImageProvider? logo;
    try {
      final bytes = await rootBundle.load('assets/images/logo_main.png');
      logo = pw.MemoryImage(bytes.buffer.asUint8List());
    } catch (_) {
      logo = null;
    }

    final summary = detail?.paymentSummary;
    final farms = detail?.farms ?? const <OrderFarm>[];
    final refund = summary?.refund;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 36),
        build: (context) => pw.Stack(
          children: [
            if (logo != null) _watermark(logo),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _header(order, logo),
                pw.SizedBox(height: 22),
                _meta(order, detail),
                pw.SizedBox(height: 18),
                _items(order),
                pw.SizedBox(height: 16),
                if (summary != null) _totals(summary),
                if (refund != null) ...[
                  pw.SizedBox(height: 10),
                  _refundNote(refund),
                ],
                if (farms.isNotEmpty) ...[
                  pw.SizedBox(height: 20),
                  _farms(farms),
                ],
                pw.Spacer(),
                _footer(summary),
              ],
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  /// Hands the finished PDF to the platform's share/save sheet.
  static Future<void> share({
    required OrdersModel order,
    required OrderDetail? detail,
  }) async {
    final bytes = await build(order: order, detail: detail);
    await Printing.sharePdf(bytes: bytes, filename: fileName(order));
  }

  // ── Pieces ────────────────────────────────────────────────────────────

  /// Faded logo behind the content. Large, centred, and light enough that the
  /// text over it stays comfortably readable.
  static pw.Widget _watermark(pw.ImageProvider logo) => pw.Positioned.fill(
    child: pw.Center(
      child: pw.Opacity(
        opacity: 0.06,
        child: pw.Image(logo, width: 380, fit: pw.BoxFit.contain),
      ),
    ),
  );

  static pw.Widget _header(OrdersModel order, pw.ImageProvider? logo) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logo != null) ...[
              pw.Image(logo, width: 42, height: 42, fit: pw.BoxFit.contain),
              pw.SizedBox(width: 10),
            ],
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Grocery Store',
                  style: pw.TextStyle(
                    fontSize: 19,
                    fontWeight: pw.FontWeight.bold,
                    color: _brandDark,
                  ),
                ),
                pw.Text(
                  'Fresh from Ghanaian farms',
                  style: const pw.TextStyle(fontSize: 9.5, color: _muted),
                ),
              ],
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'RECEIPT',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
                letterSpacing: 2,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              codeFor(order),
              style: pw.TextStyle(
                fontSize: 11,
                color: _brand,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _meta(OrdersModel order, OrderDetail? detail) {
    final address = detail?.deliveryAddress;
    final isPickup = (order.fulfilment ?? 'delivery') == 'pickup';

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: _block('Order date', Format.date(order.createdAt)),
          ),
          pw.Expanded(child: _block('Status', order.status.label)),
          pw.Expanded(
            child: _block(
              isPickup ? 'Collection' : 'Delivery',
              // Plain ASCII throughout: the standard PDF fonts have no glyph
              // for an em dash, and a missing glyph vanishes silently.
              isPickup ? 'Collected from the farm' : (address?.oneLine ?? '-'),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _block(String label, String value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: _muted)),
      pw.SizedBox(height: 3),
      pw.Text(value, style: const pw.TextStyle(fontSize: 10.5, color: _ink)),
    ],
  );

  static pw.Widget _items(OrdersModel order) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionLabel('Items'),
        pw.SizedBox(height: 6),
        pw.Table(
          columnWidths: const {
            0: pw.FlexColumnWidth(5),
            1: pw.FlexColumnWidth(1.4),
            2: pw.FlexColumnWidth(2),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: _line)),
              ),
              children: [
                _cell('Item', bold: true),
                _cell('Qty', bold: true, align: pw.TextAlign.center),
                _cell('Amount', bold: true, align: pw.TextAlign.right),
              ],
            ),
            for (final item in order.items)
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: _line)),
                ),
                children: [
                  _cell(item.name),
                  _cell('${item.quantity}', align: pw.TextAlign.center),
                  _cell(_money(item.lineTotal), align: pw.TextAlign.right),
                ],
              ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _totals(PaymentSummary s) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.SizedBox(
          width: 250,
          child: pw.Column(
            children: [
              _totalRow('Subtotal', s.subtotal),
              _totalRow('Delivery charge', s.deliveryFee),
              _totalRow('Service charge', s.serviceFee),
              _totalRow('Transaction fee', s.transactionFee),
              pw.Divider(color: _line, height: 14),
              _totalRow('Total paid', s.total, bold: true),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _refundNote(OrderRefund refund) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFFFF6E5),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            refund.isDone
                ? 'Refunded ${_money(refund.amount)}'
                : 'Refund of ${_money(refund.amount)} in progress',
            style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
          ),
          if (refund.withheld > 0) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              '${_money(refund.withheld)} kept for payment and '
              'processing charges.',
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _farms(List<OrderFarm> farms) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionLabel(farms.length == 1 ? 'Supplied by' : 'Supplied by'),
        pw.SizedBox(height: 6),
        for (final f in farms)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text(
              [
                f.name,
                f.location,
                f.phoneNumber,
              ].whereType<String>().where((e) => e.isNotEmpty).join('  |  '),
              style: const pw.TextStyle(fontSize: 10, color: _ink),
            ),
          ),
      ],
    );
  }

  static pw.Widget _footer(PaymentSummary? s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: _line),
        pw.SizedBox(height: 4),
        if (s?.reference != null)
          pw.Text(
            'Transaction ID: ${s!.reference}',
            style: const pw.TextStyle(fontSize: 8.5, color: _muted),
          ),
        pw.SizedBox(height: 2),
        pw.Text(
          'Thank you for shopping with Grocery Store.',
          style: const pw.TextStyle(fontSize: 9, color: _muted),
        ),
      ],
    );
  }

  static pw.Widget _sectionLabel(String text) => pw.Text(
    text.toUpperCase(),
    style: pw.TextStyle(
      fontSize: 9,
      color: _brandDark,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: 1.2,
    ),
  );

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6),
    child: pw.Text(
      text,
      textAlign: align,
      style: pw.TextStyle(
        fontSize: 10,
        color: _ink,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );

  static pw.Widget _totalRow(
    String label,
    double amount, {
    bool bold = false,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: bold ? 11.5 : 10,
            color: bold ? _ink : _muted,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          _money(amount),
          style: pw.TextStyle(
            fontSize: bold ? 11.5 : 10,
            color: bold ? _brandDark : _ink,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    ),
  );
}
