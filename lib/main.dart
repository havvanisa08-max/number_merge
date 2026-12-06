import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/app_services.dart';
import 'ui/locale.dart';
import 'ui/screens/menu_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final services = await AppServices.create();
  runApp(NumberMergeApp(services: services));
}

class NumberMergeApp extends StatelessWidget {
  final AppServices services;

  const NumberMergeApp({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final storage = services.storage;
    return AppScope(
      services: services,
      // Dil ayarı değişince uygulama yeni dille yeniden çizilir.
      child: ListenableBuilder(
        listenable: storage,
        builder: (context, _) => MaterialApp(
          title: 'Number Merge',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          supportedLocales: appLocales,
          localizationsDelegates: appLocalizationsDelegates,
          // Oyuncu dil seçtiyse o; seçmediyse (null) telefonun dili.
          locale: storage.languageCode == null
              ? null
              : resolveAppLocale(storage.languageCode, null),
          localeListResolutionCallback: (deviceLocales, _) =>
              resolveAppLocale(null, deviceLocales),
          home: const MenuScreen(),
        ),
      ),
    );
  }
}
