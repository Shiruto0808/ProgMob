import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'providers/auth_provider.dart';
import 'app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkAuth()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return MaterialApp.router(
            title: 'Koperasi Web',
            theme: ThemeData(
              primaryColor: AppConstants.primaryColor,
              scaffoldBackgroundColor: AppConstants.backgroundColor,
              colorScheme: ColorScheme.fromSeed(seedColor: AppConstants.primaryColor),
              useMaterial3: true,
              fontFamily: 'Roboto', // Default standard font
            ),
            routerConfig: AppRouter.router(authProvider),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
