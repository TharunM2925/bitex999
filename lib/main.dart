import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/storage_service.dart';
import 'providers/user_provider.dart';
import 'providers/agent_kyc_provider.dart';
import 'providers/delivery_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/onboarding/splash_screen.dart';
import 'firebase_options.dart';
import 'widgets/phone_frame_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const Bitex99App());
}

class Bitex99App extends StatelessWidget {
  const Bitex99App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => DatabaseService()),
        Provider(create: (_) => StorageService()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AgentKycProvider()),
        ChangeNotifierProvider(create: (_) => DeliveryProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Bitex99 Preview',
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(),
            home: PhoneFrameWrapper(
              child: MaterialApp(
                title: 'Bitex99',
                debugShowCheckedModeBanner: false,
                theme: themeProvider.currentThemeData,
                darkTheme: AppTheme.darkTheme,
                home: const SplashScreen(),
              ),
            ),
          );
        },
      ),
    );
  }
}
