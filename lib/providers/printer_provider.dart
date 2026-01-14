import 'dart:typed_data';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/printer_service.dart';

class PrinterProvider extends ChangeNotifier {
  PrinterProvider(this._service);

  final PrinterService _service;

  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _connected;
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;

  List<BluetoothDevice> get devices => _devices;
  BluetoothDevice? get connected => _connected;
  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  String? get error => _error;

  Future<void> scan() async {
    _error = null;
    _isScanning = true;
    notifyListeners();
    try {
      final statusScan = await Permission.bluetoothScan.request();
      final statusConnect = await Permission.bluetoothConnect.request();
      if (!statusScan.isGranted || !statusConnect.isGranted) {
        _error = 'Izin bluetooth belum diberikan';
        return;
      }
      _devices = await _service.scanBondedDevices();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> connect(BluetoothDevice device) async {
    _error = null;
    _isConnecting = true;
    notifyListeners();
    try {
      final ok = await _service.connect(device);
      if (ok) {
        _connected = device;
      } else {
        _error = 'Gagal konek';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    await _service.disconnect();
    _connected = null;
    notifyListeners();
  }

  Future<void> printBytes(Uint8List bytes, {int copies = 1}) async {
    await _service.printImageBytes(bytes, copies: copies);
  }

  Future<void> printTest(String footer) async {
    await _service.printTest(footer: footer);
  }
}

