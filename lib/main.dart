import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart' as app_auth;
import 'ui/screens/main_screen.dart';
import 'ui/screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => app_auth.AuthProvider()),
      ],
      child: MaterialApp(
        title: 'Fresh Tarts',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<app_auth.AuthProvider>(
          builder: (context, authProvider, _) {
            // Mostrar loading mientras se verifica el estado de auth
            if (authProvider.isLoading) {
              return const Scaffold(
                backgroundColor: AppColors.background,
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.accentPink,
                  ),
                ),
              );
            }
            // Si hay usuario autenticado, ir a MainScreen
            if (authProvider.user != null) {
              return const MainScreen();
            }
            // Si no, mostrar pantalla de bienvenida
            return const WelcomeScreen();
          },
        ),
      ),
    );
  }
}
