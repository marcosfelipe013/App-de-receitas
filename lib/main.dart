import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'providers/auth_provider.dart';
import 'providers/recipe_provider.dart';
import 'providers/favorites_provider.dart';
import 'services/hive_service.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await HiveService.init();
  // Mantemos o uso de MultiProvider, mas de forma direta e clara
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => RecipeProvider()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Receitas App',
      debugShowCheckedModeBanner: false,
      // Tema simples: cor principal sem configurações avançadas
      theme: ThemeData(primarySwatch: Colors.deepOrange),
      // Tela inicial: tela de login
      home: const LoginScreen(),
    );
  }
}
