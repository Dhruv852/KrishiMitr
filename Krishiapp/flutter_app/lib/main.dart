import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:krishimitr/providers/auth_provider.dart';
import 'package:krishimitr/providers/blockchain_provider.dart';
import 'package:krishimitr/providers/wallet_provider.dart';
import 'package:krishimitr/screens/splash_screen.dart';
import 'package:krishimitr/screens/wallet_details_screen.dart';
import 'package:krishimitr/theme/app_theme.dart';
import 'package:krishimitr/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BlockchainProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
      ],
      child: MaterialApp(
        title: 'KrishiMitr',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/wallet': (context) => const WalletDetailsScreen(),
        },
      ),
    );
  }
}
