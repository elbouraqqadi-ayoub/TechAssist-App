import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/admin/screens/dashboard_screen.dart';
import 'features/demande/screens/client_home_screen.dart';
import 'features/technicien/screens/technicien_home_screen.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Message en arrière-plan : ${message.notification?.title}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    print('Firebase non configuré : $e');
  }

  // Stripe
  Stripe.publishableKey = 'pk_test_VOTRE_CLE_PUBLIQUE_STRIPE';
  await Stripe.instance.applySettings();

  runApp(const TechAssistApp());
}

class TechAssistApp extends StatelessWidget {
  const TechAssistApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(AuthRepository(apiClient)),
        ),
      ],
      child: MaterialApp(
        title: 'TechAssist',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (ctx) => const LoginScreen(),
          '/client': (ctx) => const ClientHomeScreen(),
          '/technicien': (ctx) => const TechnicienHomeScreen(),
          '/admin': (ctx) => const DashboardScreen(),
        },
      ),
    );
  }
}
