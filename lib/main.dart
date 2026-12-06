import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/app_services.dart';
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
    return AppScope(
      services: services,
      child: MaterialApp(
        title: 'Number Merge',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MenuScreen(),
      ),
    );
  }
}
