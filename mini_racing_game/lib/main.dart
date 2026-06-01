import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/auth_service.dart';
import 'services/audio_service.dart';
import 'utils/app_routes.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lobby_screen.dart';
import 'screens/game_screen.dart';
import 'screens/result_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.init();
  await AudioService().init();
  
  // Lock app orientation to landscape for optimal racing track layout
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  runApp(const MiniRacingGameApp());
}

class MiniRacingGameApp extends StatelessWidget {
  const MiniRacingGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    // If a session exists, go directly to Home screen, otherwise go to Login screen
    final initialRoute = AuthService.currentUser != null ? AppRoutes.home : AppRoutes.login;

    return MaterialApp(
      title: 'Bảy Núi Cow Racing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF4CAF50), // Grass Green
        scaffoldBackgroundColor: const Color(0xFF131A12), // Deep Grassy Soil
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4CAF50),
          secondary: Color(0xFFFFC107), // Sun Gold
          surface: Color(0xFF261D15), // Earthen Barn Wood
        ),
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.lobby: (context) => const LobbyScreen(),
        AppRoutes.game: (context) => const GameScreen(),
        AppRoutes.result: (context) => const ResultScreen(),
      },
    );
  }
}