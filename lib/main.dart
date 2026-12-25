import 'package:material_ui/material_ui.dart';

import './firebase_config.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_screen.dart';
import 'services/login_service.dart';

/// Initializes Firebase before displaying the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  runApp(const StudentAssistantApp());
}

/// Shows the chat when a Firebase user is signed in.
class StudentAssistantApp extends StatelessWidget {
  const StudentAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkColors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF8C7BFF),
      brightness: Brightness.dark,
    );
    final loginService = LoginService();

    return MaterialApp(
      title: 'AI Student Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: darkColors,
        scaffoldBackgroundColor: const Color(0xFF10111B),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkColors.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: StreamBuilder(
        stream: loginService.changes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user == null) return const AuthScreen();
          return ChatScreen(
            key: ValueKey(user.uid),
            onSignOut: loginService.signOut,
          );
        },
      ),
    );
  }
}