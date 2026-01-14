import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/booth_provider.dart';
import 'providers/printer_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'services/printer_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.cameras});

  final List<CameraDescription> cameras;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              SettingsProvider(StorageService())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => PrinterProvider(PrinterService()),
        ),
        ChangeNotifierProvider(
          create: (_) => BoothProvider(cameras: cameras),
        ),
      ],
      child: MaterialApp(
        title: 'Offline Photobooth',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
