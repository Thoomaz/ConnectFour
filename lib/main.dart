import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'controllers/game_controller.dart';
import 'screens/game_screen.dart';
import 'theme/game_theme.dart';

void main() {
  runApp(const Connect4App());
}

class Connect4App extends StatelessWidget {
  const Connect4App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: MaterialApp(
        title: 'Connect 4',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const GameScreen(),
      ),
    );
  }
}
