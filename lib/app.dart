import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/screens/app_shell.dart';
import 'package:les_cayes/theme/app_theme.dart';

class LesCayesApp extends StatelessWidget {
  const LesCayesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Les Cayes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
