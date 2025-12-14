import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';
import 'firebase_options.dart';
import 'config/theme.dart';
import 'providers/theme_provider.dart';
import 'providers/data_provider.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'services/security_service.dart';
import 'screens/home_screen.dart';
import 'screens/pin_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase with timeout
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        throw TimeoutException('Firebase init timeout');
      },
    );
  } catch (e) {
    // App will continue without Firebase
  }

  try {
    // Initialize services
    await DatabaseService.init();
    await NotificationService().init();
  } catch (e) {
    // Handle initialization error
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Money POV',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const SecurityWrapper(),
          );
        },
      ),
    );
  }
}

class SecurityWrapper extends StatefulWidget {
  const SecurityWrapper({super.key});

  @override
  State<SecurityWrapper> createState() => _SecurityWrapperState();
}

class _SecurityWrapperState extends State<SecurityWrapper> {
  final SecurityService _securityService = SecurityService();
  bool _isAuthenticated = false;
  bool _isLoading = true;
  bool _initializationComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Simulate some initialization time for better UX
      await Future.delayed(const Duration(milliseconds: 1500));

      // Check security
      await _checkSecurity();

      if (mounted) {
        setState(() {
          _initializationComplete = true;
        });
      }
    } catch (e) {
      // On error, still try to show the app
      if (mounted) {
        await _checkSecurity();
        setState(() {
          _initializationComplete = true;
        });
      }
    }
  }

  Future<void> _checkSecurity() async {
    try {
      // Skip authentication - go directly to app
      // Users can optionally set up PIN from Settings
      final isPinSet = await _securityService.isPinSet();

      if (!mounted) return;

      if (!isPinSet) {
        setState(() {
          _isAuthenticated = true;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      // On error, go to home screen anyway
      if (mounted) {
        setState(() {
          _isAuthenticated = true;
          _isLoading = false;
        });
      }
    }
  }

  void _onAuthSuccess() {
    setState(() {
      _isAuthenticated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show splash screen while initializing
    if (!_initializationComplete) {
      return const SplashScreen();
    }

    // Show loading indicator while checking security
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_isAuthenticated) {
      return PinScreen(isSetup: false, onSuccess: _onAuthSuccess);
    }

    return const HomeScreen();
  }
}
