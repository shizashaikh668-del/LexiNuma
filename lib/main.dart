import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/services/ad_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/user_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await StorageService.init();
  await AdService.instance.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: const LexiNumaApp(),
    ),
  );
}

class LexiNumaApp extends StatelessWidget {
  const LexiNumaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LexiNuma',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
