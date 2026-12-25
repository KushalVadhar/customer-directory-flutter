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
    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff5147d9),
          brightness: brightness,
        ).copyWith(
          surface: brightness == Brightness.light
              ? Colors.white
              : const Color(0xff1c2235),
          primary: brightness == Brightness.light
              ? const Color(0xff5046c7)
              : const Color(0xffbdb8ff),
        );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff2f4fa)
          : const Color(0xff101421),
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.light
            ? const Color(0xfff2f4fa)
            : const Color(0xff101421),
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
