// main.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/business.dart';
import 'models/product.dart';
import 'models/purchase_batch.dart';
import 'models/recipe.dart';
import 'models/recipe_ingredient.dart';
import 'models/production.dart';
import 'models/manual_usage.dart';
import 'models/user.dart';
import 'screens/login_screen.dart';
import 'screens/business_selector_screen.dart';
import 'services/auth_service.dart';
import 'services/theme_service.dart';
import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) {
    print("Starting CostCraft app...");
  }

  await Hive.initFlutter();
  if (kDebugMode) {
    print("Hive initialized");
  }

  // Register adapters
  Hive.registerAdapter(BusinessAdapter());
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(PurchaseBatchAdapter());
  Hive.registerAdapter(RecipeAdapter());
  Hive.registerAdapter(RecipeIngredientAdapter());
  Hive.registerAdapter(ProductionAdapter());
  Hive.registerAdapter(ManualUsageAdapter());
  Hive.registerAdapter(UserAdapter());
  if (kDebugMode) {
    print("All adapters registered");
  }

  // Open boxes
  await Hive.openBox<Business>('businessBox');
  await Hive.openBox<Product>('productBox');
  await Hive.openBox<PurchaseBatch>('purchaseBatchBox');
  await Hive.openBox<Recipe>('recipeBox');
  await Hive.openBox<RecipeIngredient>('recipeIngredientBox');
  await Hive.openBox<Production>('productionBox');
  await Hive.openBox<ManualUsage>('manualUsageBox');
  await Hive.openBox<User>('userBox');
  await Hive.openBox<String>('sessionBox');
  if (kDebugMode) {
    print("All Hive boxes opened");
  }

  // Load theme preference
  final isDarkMode = await SettingsService.isDarkMode();

  runApp(
    ProviderScope(
      child: MyApp(initialDarkMode: isDarkMode),
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool initialDarkMode;
  const MyApp({super.key, required this.initialDarkMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;
  final _authService = AuthService();
  bool _isLoggedIn = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final isLoggedIn = await _authService.isLoggedIn();
    if (mounted) {
      setState(() {
        _isLoggedIn = isLoggedIn;
        _isChecking = false;
      });
    }
  }

  Future<void> _toggleTheme() async {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    await SettingsService.setDarkMode(_isDarkMode);
  }

  void _handleLogin() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CostCraft',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? ThemeService.darkTheme : ThemeService.lightTheme,
      home: _isChecking
          ? const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading...'),
            ],
          ),
        ),
      )
          : _isLoggedIn
          ? BusinessSelectorScreen(
        onThemeToggle: _toggleTheme,
        isDarkMode: _isDarkMode,
        onLogout: _handleLogout,
      )
          : LoginScreen(
        onLoginSuccess: _handleLogin,
      ),
    );
  }
}