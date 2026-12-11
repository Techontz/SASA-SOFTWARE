import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/shell.dart';
import 'screens/sign_in.dart';
import 'state/session.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final session = Session()..restore();
  runApp(ChangeNotifierProvider.value(value: session, child: const SasaApp()));
}

class SasaApp extends StatefulWidget {
  const SasaApp({super.key});

  @override
  State<SasaApp> createState() => _SasaAppState();
}

class _SasaAppState extends State<SasaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final system = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final dark = session.appearance == Appearance.dark || (session.appearance == Appearance.system && system == Brightness.dark);
    final palette = dark ? Palette.dark : Palette.light;

    SystemChrome.setSystemUIOverlayStyle(
      (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent),
    );

    Widget home;
    if (session.restoring) {
      home = Scaffold(backgroundColor: palette.bg, body: Center(child: Image.asset(dark ? 'assets/mark.png' : 'assets/icon.png', width: 88)));
    } else if (session.user == null) {
      home = const SignInScreen();
    } else {
      home = Shell(key: ValueKey('${session.user!.id}-${session.project?.id}'));
    }

    return PaletteScope(
      palette: palette,
      child: MaterialApp(
        title: 'SASA',
        debugShowCheckedModeBanner: false,
        theme: themeFor(palette),
        builder: (context, child) => PaletteScope(palette: palette, child: ColoredBox(color: palette.bg, child: child!)),
        home: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: home),
      ),
    );
  }
}
