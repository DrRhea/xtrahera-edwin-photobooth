import 'dart:io';
import 'dart:typed_data';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class PrinterService {
  PrinterService();

  final BlueThermalPrinter _bluetooth = BlueThermalPrinter.instance;

  Future<List<BluetoothDevice>> scanBondedDevices() async {
    return await _bluetooth.getBondedDevices();
  }

  Future<bool> connect(BluetoothDevice device) async {
    try {
      await _bluetooth.disconnect();
    } catch (_) {
      // safe to ignore if not connected
    }
    try {
      await _bluetooth.connect(device);
    } catch (_) {}
    return await isConnected();
  }

  Future<void> disconnect() async {
    try {
      await _bluetooth.disconnect();
    } catch (_) {
      // ignore failures when already disconnected
    }
  }

  Future<bool> isConnected() async {
    return (await _bluetooth.isConnected) ?? false;
  }

  Future<void> printImageBytes(Uint8List bytes, {int copies = 1}) async {
    if (!await isConnected()) {
      throw Exception('Printer belum terhubung');
    }

    final processed = _prepareForThermal(bytes);
    final path = await _persistToFile(processed);

    for (var i = 0; i < copies; i++) {
      await _bluetooth.printImage(path);
      await _bluetooth.printNewLine();
    }
  }

  Future<void> printTest({String footer = ''}) async {
    final img.Image canvas = img.Image(width: 384, height: 240);
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    img.drawString(
      canvas,
      'Test Cetak',
      font: img.arial48,
      x: 32,
      y: 30,
    );
    img.drawString(
      canvas,
      'Thermal Printer OK',
      font: img.arial24,
      x: 32,
      y: 120,
    );
    if (footer.isNotEmpty) {
      img.drawString(
        canvas,
        footer,
        font: img.arial24,
        x: 32,
        y: 170,
      );
    }
    final data = Uint8List.fromList(img.encodePng(canvas));
    await printImageBytes(data, copies: 1);
  }

  Uint8List _prepareForThermal(Uint8List source) {
    final decoded = img.decodeImage(source);
    if (decoded == null) {
      throw Exception('Gagal membaca gambar');
    }
    // 58mm printer lebar ~384px
    final resized = img.copyResize(decoded, width: 384);
    final monochrome = img.grayscale(resized);
    return Uint8List.fromList(img.encodePng(monochrome));
  }

  Future<String> _persistToFile(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/strip_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

