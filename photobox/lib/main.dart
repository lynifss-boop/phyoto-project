import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/y2k_theme.dart';
import 'screens/home_frame_selection_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(
    const ProviderScope(
      child: Y2KPhotoboxApp(),
    ),
  );
}

class Y2KPhotoboxApp extends StatelessWidget {
  const Y2KPhotoboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Y2K Photobox',
      debugShowCheckedModeBanner: false,
      theme: Y2KTheme.darkTheme,
      home: const HomeFrameSelectionScreen(),
    );
  }
}
