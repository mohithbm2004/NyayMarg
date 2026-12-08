import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'providers/jc/judges_cases_provider.dart';
import 'theme/app_theme.dart';
import 'core/constants.dart';
import 'core/hive_service.dart';
import 'screens/main_shell.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Disable runtime fetching if you plan to bundle fonts in assets for offline use
  // GoogleFonts.config.allowRuntimeFetching = false;

  await dotenv.load(fileName: '.env');
  await HiveService.init();

  const storage = FlutterSecureStorage();
  final token = await storage.read(key: AppConstants.tokenKey);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => JudgesProvider()),
        ChangeNotifierProvider(create: (_) => CasesProvider()),
      ],
      child: NyayMargApp(isLoggedIn: token != null && token.isNotEmpty),
    ),
  );
}

class NyayMargApp extends StatelessWidget {
  final bool isLoggedIn;
  const NyayMargApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      routes: {
        '/splash':    (_) => const SplashScreen(),
        '/login':     (_) => const LoginScreen(),
        '/register':  (_) => const RegisterScreen(),
        '/dashboard': (_) => const MainShell(),
      },
    );
  }
}
