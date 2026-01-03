import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rrosxsxdpsqdzdcgwazn.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJyb3N4c3hkcHNxZHpkY2d3YXpuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjYzOTk2NTYsImV4cCI6MjA4MTk3NTY1Nn0.ybwu2_yEVetd5l1A7pxK5AY7SLo7w2FTkTyFB52Ydqg',
  );

  runApp(const DrivingTestApp());
}

final supabase = Supabase.instance.client;

class DrivingTestApp extends StatelessWidget {
  const DrivingTestApp({super.key});

  Future<String?> _checkSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Haydovchilik Testi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: FutureBuilder<String?>(
        future: _checkSavedUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            return HomeScreen(username: snapshot.data!);
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
