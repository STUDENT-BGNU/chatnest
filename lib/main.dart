import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'utils/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env for the Gemini API key (Doubt Board AI answers + StudyBot).
  // Falls back silently if the file is missing so the rest of the app
  // (chat, groups, profile) still works without AI.
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {
    debugPrint('No .env file found — AI features will be disabled until one is added.');
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ChatNestApp());
}

class ChatNestApp extends StatelessWidget {
  const ChatNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppAuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ChatNest',
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
