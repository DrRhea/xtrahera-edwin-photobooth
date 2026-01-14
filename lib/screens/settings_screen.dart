import 'dart:io';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/printer_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _footerController;
  BluetoothDevice? _selected;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _footerController = TextEditingController(text: settings.footerText);
    Future.microtask(() {
      context.read<PrinterProvider>().scan();
    });
  }

  @override
  void dispose() {
    _footerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPrinterSection(),
                const SizedBox(height: 24),
                _buildFooterSection(),
                const SizedBox(height: 24),
                _buildLogoSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrinterSection() {
    return Consumer<PrinterProvider>(
      builder: (context, printer, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bluetooth Printer',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: printer.isScanning ? null : printer.scan,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButton<BluetoothDevice>(
                  isExpanded: true,
                  value: _selected,
                  hint: const Text('Pilih printer'),
                  items: printer.devices
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(d.name ?? d.address ?? 'Device'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selected = val),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: printer.isConnecting || _selected == null
                            ? null
                            : () async {
                                await printer.connect(_selected!);
                                if (!mounted) return;
                                final msg = printer.connected != null
                                    ? 'Terhubung ke ${printer.connected?.name ?? 'printer'}'
                                    : 'Gagal konek';
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(msg)),
                                );
                              },
                        icon: const Icon(Icons.bluetooth_connected),
                        label: const Text('Konek'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: printer.connected == null
                            ? null
                            : () async {
                                await printer.disconnect();
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Terputus dari printer')),
                                );
                              },
                        child: const Text('Putuskan'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: printer.connected == null
                      ? null
                      : () async {
                          final settings =
                              context.read<SettingsProvider>().footerText;
                          try {
                            await printer.printTest(settings);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Tes cetak dikirim')),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text('Tes cetak gagal: ${e.toString()}')),
                            );
                          }
                        },
                  icon: const Icon(Icons.print),
                  label: const Text('Test Print'),
                ),
                if (printer.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      printer.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooterSection() {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Footer Text',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _footerController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Tulisan bawah strip',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () async {
                      await settings.updateFooter(_footerController.text);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Footer tersimpan')),
                      );
                    },
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoSection() {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final path = settings.logoPath;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Header Logo',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: path != null && path.isNotEmpty
                      ? Image.file(File(path))
                      : Image.asset('assets/default_logo.png'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickLogo(settings),
                        icon: const Icon(Icons.image),
                        label: const Text('Pilih Logo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await settings.resetLogo();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Logo dikembalikan ke default')),
                          );
                        },
                        child: const Text('Reset Default'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickLogo(SettingsProvider settings) async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    await settings.updateLogoPath(file.path);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logo diperbarui')),
    );
  }
}

