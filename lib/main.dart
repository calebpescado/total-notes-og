import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:note_app/data/note_data.dart';
import 'package:note_app/models/theme.dart';
import 'package:note_app/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:note_app/l10n/l10n.dart';
import 'package:flutter_gen/gen_l10n/app_localization.dart';

Future<void> main() async {
  await Hive.initFlutter();
  await Hive.openBox('notesBox');

  runApp(
    ChangeNotifierProvider(
      create: (context) => NoteData(), // Crear una instancia de NoteData aquí
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();

  static void setLocale(BuildContext context, Locale newLocale) {
    _MainAppState? state = context.findAncestorStateOfType<_MainAppState>();
    state?.setLocale(newLocale);
  }
}

class _MainAppState extends State<MainApp> {
  Locale? _locale;

  setLocale(Locale locale) {
    _locale = locale;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Provider.of<NoteData>(context).prepareData();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NoteData(),
      builder: (context, child) => MaterialApp(
        supportedLocales: L10n.all,
        locale: _locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate
        ],
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: Provider.of<NoteData>(context).getThemeMode(),
        home: const SplashScreen(),
      ),
    );
  }
}
