import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/api_client.dart';
import 'core/auth_storage.dart';
import 'core/session_controller.dart';
import 'scenes/home/home_factory.dart';
import 'scenes/login/login_factory.dart';
import 'theme/motocare_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF14171D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MotoCareApp());
}

class MotoCareApp extends StatefulWidget {
  const MotoCareApp({super.key});

  @override
  State<MotoCareApp> createState() => _MotoCareAppState();
}

class _MotoCareAppState extends State<MotoCareApp> {
  late final ApiClient api;
  late final SessionController session;

  @override
  void initState() {
    super.initState();
    api = ApiClient();
    session = SessionController(api, storage: const AuthStorage());
    session.initialize();
  }

  @override
  void dispose() {
    session.dispose();
    api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tftDark = MotoCareTheme.dark();
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => MaterialApp(
        title: 'MotoCare',
        debugShowCheckedModeBanner: false,
        theme: tftDark,
        darkTheme: tftDark,
        themeMode: ThemeMode.dark,
        home: session.initializing
            ? const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              )
            : session.authenticated
                ? HomeFactory.make(
                    key: const ValueKey('home'),
                    session: session,
                  )
                : LoginFactory.make(
                    key: const ValueKey('login'),
                    session: session,
                  ),
      ),
    );
  }
}
