import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/auth_storage.dart';
import 'core/session_controller.dart';
import 'scenes/home/home_view.dart';
import 'scenes/login/login_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MotoCareApp());
}

class MotoCareApp extends StatefulWidget {
  const MotoCareApp({super.key});
  @override
  State<MotoCareApp> createState()=>_MotoCareAppState();
}
class _MotoCareAppState extends State<MotoCareApp> {
  late final ApiClient api;
  late final SessionController session;
  @override
  void initState() {
    super.initState();
    api=ApiClient();
    session=SessionController(api,storage:const AuthStorage());
    session.addListener(_refresh);
    session.initialize();
  }
  void _refresh(){if(mounted)setState((){});}
  @override
  void dispose(){session.removeListener(_refresh);session.dispose();api.dispose();super.dispose();}
  @override
  Widget build(BuildContext context) => MaterialApp(
    title:'MotoCare',debugShowCheckedModeBanner:false,
    theme:AppTheme.light(),darkTheme:AppTheme.dark(),
    home:session.initializing
      ? const Scaffold(body:Center(child:CircularProgressIndicator()))
      : session.authenticated
        ? HomeView(key:const ValueKey('home'),session:session)
        : LoginView(key:const ValueKey('login'),session:session),
  );
}
