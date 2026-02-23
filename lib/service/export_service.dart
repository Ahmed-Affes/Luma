import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ExportService {
  static Future<bool> exportDreamsAsPdf() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return false;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .orderBy('timestamp')
          .get();

      if (snapshot.docs.isEmpty) return false;

      final pdf = pw.Document();

      // Cover page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Luma Dream Journal', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 16),
              pw.Text('Exported: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}'),
              pw.SizedBox(height: 12),
              pw.Text('Total dreams: ${snapshot.docs.length}'),
              pw.SizedBox(height: 40),
            ],
          ),
        ),
      );

      int dreamNumber = 1;

      for (final doc in snapshot.docs) {
        final currentNumber = dreamNumber;
        final data = doc.data();

        final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
        final title = data['title']?.toString().trim() ?? 'No title';
        final dream = data['originalDream']?.toString().trim() ?? '';
        final meaning = data['generatedText']?.toString().trim() ?? '';
        final imageUrl = data['imageUrl']?.toString();

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(40),
            build: (context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Dream #$currentNumber - $title',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),

                if (timestamp != null)
                  pw.Text(DateFormat('MMMM d, yyyy - HH:mm').format(timestamp)),

                pw.SizedBox(height: 24),
                pw.Text('Dream:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text(dream),

                pw.SizedBox(height: 24),
                pw.Text('Meaning:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text(meaning),

                pw.SizedBox(height: 24),
                pw.Text('Image:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                if (imageUrl != null && imageUrl.isNotEmpty)
                  pw.UrlLink(
                    destination: imageUrl,
                    child: pw.Text(imageUrl, style: const pw.TextStyle(color: PdfColors.blue)),
                  )
                else
                  pw.Text('No image'),

                pw.Spacer(),
              ],
            ),
          ),
        );

        dreamNumber++;
      }

      // Save & Share
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/luma_dreams.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'My Luma Dream Journal',
      );

      return true;
    } catch (e) {
      print('Export error: $e');
      return false;
    }
  }
}