import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/directory.dart';
import 'screens/directory_screen.dart';
import 'services/customer_service.dart';

import 'providers/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = Preferences(SharedPreferencesAsync());
  await preferences.restore();
  runApp(
    Provider(
      create: (_) => http.Client(),
      dispose: (_, client) => client.close(),
      child: Builder(
        builder: (context) => DirectoryApp(
          CustomerService(
            context.read<http.Client>(),
            SharedPreferencesAsync(),
          ),
          preferences: preferences,
        ),
      ),
    ),
  );
}

class DirectoryApp extends StatelessWidget {
  const DirectoryApp(this.source, {this.preferences, super.key});
  final CustomerSource source;
  final Preferences? preferences;
  ThemeData theme(Brightness brightness) {
    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff00776c),
          brightness: brightness,
        ).copyWith(
          surface: brightness == Brightness.light
              ? Colors.white
              : const Color(0xff172e30),
          primary: brightness == Brightness.light
              ? const Color(0xff006b60)
              : const Color(0xff7be8cb),
        );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff1f6f5)
          : const Color(0xff0b1c1f),
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.light
            ? const Color(0xfff1f6f5)
            : const Color(0xff0b1c1f),
        scrolledUnderElevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => preferences ?? Preferences()),
      ChangeNotifierProvider(create: (_) => Directory(source)..refresh()),
    ],
    child: Builder(
      builder: (context) => MaterialApp(
        themeMode: context.select<Preferences, ThemeMode>((p) => p.mode),
        title: 'Directory',
        debugShowCheckedModeBanner: false,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        home: const DirectoryScreen(),
      ),
    ),
  );
}
