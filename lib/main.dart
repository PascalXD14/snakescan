import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'presentation/blocs/education/education_bloc.dart';
import 'presentation/blocs/history/history_bloc.dart';
import 'presentation/blocs/scan/scan_bloc.dart';
import 'presentation/pages/main_navigation_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final injection = await AppInjection.init();
  runApp(SnakeScanApp(injection: injection));
}

class SnakeScanApp extends StatelessWidget {
  final AppInjection? injection;

  const SnakeScanApp({super.key, this.injection});

  @override
  Widget build(BuildContext context) {
    final di = injection ?? AppInjection.syncFallback();

    return MultiBlocProvider(
      providers: [
        BlocProvider<ScanBloc>(create: (_) => di.createScanBloc()),
        BlocProvider<HistoryBloc>(create: (_) => di.createHistoryBloc()),
        BlocProvider<EducationBloc>(create: (_) => di.createEducationBloc()),
      ],
      child: MaterialApp(
        title: 'SnakeScan - Optimasi CNN-PSO',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const MainNavigationPage(),
      ),
    );
  }
}
