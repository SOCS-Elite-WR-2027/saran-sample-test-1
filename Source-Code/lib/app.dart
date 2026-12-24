import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'state/app_controller.dart';

class RemindMeThereApp extends StatefulWidget {
  final AppController? controller;
  final Duration splashDelay;

  const RemindMeThereApp({
    super.key,
    this.controller,
    this.splashDelay = const Duration(milliseconds: 1400),
  });

  @override
  State<RemindMeThereApp> createState() => _RemindMeThereAppState();
}

class _RemindMeThereAppState extends State<RemindMeThereApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.themeMode,
          home: SplashScreen(
            controller: _controller,
            delay: widget.splashDelay,
          ),
        );
      },
    );
  }
}
