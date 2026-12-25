import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/directory.dart';
import 'screens/directory_screen.dart';
import 'services/customer_service.dart';

void main() => runApp(
  Provider(
    create: (_) => http.Client(),
    dispose: (_, client) => client.close(),
    child: Builder(
      builder: (context) => DirectoryApp(
        CustomerService(context.read<http.Client>(), SharedPreferencesAsync()),
      ),
    ),
  ),
);

class DirectoryApp extends StatelessWidget {
  const DirectoryApp(this.source, {super.key});
  final CustomerSource source;
  ThemeData theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff006958),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surfaceContainerLow,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surfaceContainerLow,
        scrolledUnderElevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => Directory(source)..refresh(),
    child: MaterialApp(
      title: 'Directory',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: const DirectoryScreen(),
    ),
  );
}
