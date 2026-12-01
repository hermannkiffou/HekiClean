import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/laundry_order.dart';

class InvoicePdfService {
  const InvoicePdfService();

  Future<Uint8List> build({
    required LaundryOrder order,
    required String customerName,
    required String customerPhone,
    required bool english,
  }) async {
    final document = pw.Document();
    final title = english ? 'INVOICE' : 'FACTURE';
    final issued = english ? 'Issued' : 'Émise le';
    final customer = english ? 'Customer' : 'Client';
    final address = english ? 'Service address' : 'Adresse de prestation';
    final period = english ? 'Pickup and delivery' : 'Ramassage et livraison';
    final itemLabel = english ? 'Item' : 'Article';
    final quantity = english ? 'Qty' : 'Qté';
    final unitPrice = english ? 'Unit price' : 'Prix unitaire';
    final lineTotal = english ? 'Amount' : 'Montant';
    final subtotal = english ? 'Subtotal' : 'Sous-total';
    final logistics = english ? 'Pickup and delivery' : 'Logistique';
    final total = english ? 'Total paid' : 'Total payé';
    final paid = english ? 'PAID IN FULL' : 'PAYÉE INTÉGRALEMENT';

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(38),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'HEKI CLEAN',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blueGrey900,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Pressing à domicile · Abidjan',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.blueGrey700,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    title,
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '#${order.id}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Text(
                    '$issued ${_date(order.createdAt, english)}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 24),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: const pw.BoxDecoration(color: PdfColors.grey100),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: _detail(customer, '$customerName\n$customerPhone'),
                ),
                pw.SizedBox(width: 18),
                pw.Expanded(child: _detail(address, order.address.details)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            period,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            '${english ? 'Pickup' : 'Ramassage'} : ${_date(order.pickupDate, english)} · ${order.pickupSlot}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            '${english ? 'Delivery' : 'Livraison'} : ${_date(order.deliveryDate, english)} · ${order.deliverySlot}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: [itemLabel, quantity, unitPrice, lineTotal],
            data: [
              for (final line in order.lines)
                [
                  line.item.name,
                  '${line.quantity}',
                  formatFcfa(line.item.price),
                  formatFcfa(line.total),
                ],
            ],
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey900,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
            columnWidths: const {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(0.7),
              2: pw.FlexColumnWidth(1.4),
              3: pw.FlexColumnWidth(1.4),
            },
          ),
          pw.SizedBox(height: 18),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 245,
              child: pw.Column(
                children: [
                  _amount(subtotal, order.subtotal),
                  _amount(logistics, order.logisticsFee),
                  pw.Divider(),
                  _amount(total, order.total, strong: true),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: const pw.BoxDecoration(color: PdfColors.green700),
              child: pw.Text(
                paid,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),
          pw.SizedBox(height: 32),
          pw.Divider(color: PdfColors.grey300),
          pw.Text(
            english
                ? 'Thank you for choosing Heki Clean.'
                : 'Merci d’avoir choisi Heki Clean.',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.blueGrey700,
            ),
          ),
        ],
      ),
    );
    return document.save();
  }

  pw.Widget _detail(String title, String value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 8,
          color: PdfColors.blueGrey700,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 5),
      pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
    ],
  );

  pw.Widget _amount(String label, int value, {bool strong = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
            pw.Text(
              formatFcfa(value),
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ],
        ),
      );

  String _date(DateTime value, bool english) {
    const monthsFr = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    const monthsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final month = english
        ? monthsEn[value.month - 1]
        : monthsFr[value.month - 1];
    return english
        ? '$month ${value.day}, ${value.year}'
        : '${value.day} $month ${value.year}';
  }
}
