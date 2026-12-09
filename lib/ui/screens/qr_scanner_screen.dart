import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});
  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _done = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Сканирование QR')),
    body: MobileScanner(onDetect: (capture) {
      if (_done) return;
      final code = capture.barcodes
          .map((item) => item.rawValue)
          .whereType<String>()
          .firstWhere((item) => item.isNotEmpty, orElse: () => '');
      if (code.isNotEmpty) { _done = true; Navigator.pop(context, code); }
    }),
  );
}
