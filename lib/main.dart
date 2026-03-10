import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_routes.dart';
import 'core/utils/service_locator.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/match_session/presentation/cubit/match_session_cubit.dart';
import 'features/match_session/presentation/screens/match_setup_screen.dart';
import 'features/match_session/presentation/screens/video_scoring_session_screen.dart';
import 'features/recordings/presentation/cubit/recordings_cubit.dart';
import 'features/recordings/presentation/screens/recordings_list_screen.dart';
import 'features/recordings/presentation/screens/video_preview_screen.dart';
import 'features/screen_recording/presentation/cubit/screen_recording_cubit.dart';
import 'features/screen_recording/presentation/screens/home_screen.dart';
import 'features/upload_recording/presentation/cubit/upload_recording_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
        BlocProvider<ScreenRecordingCubit>(
          create: (_) => sl<ScreenRecordingCubit>(),
        ),
        BlocProvider<UploadRecordingCubit>(
          create: (_) => sl<UploadRecordingCubit>(),
        ),
        BlocProvider<RecordingsCubit>(create: (_) => sl<RecordingsCubit>()),
        BlocProvider<MatchSessionCubit>(create: (_) => sl<MatchSessionCubit>()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: Colors.transparent,
          ),
        ),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppRoutes.splash:
              return MaterialPageRoute(builder: (_) => const SplashScreen());
            case AppRoutes.login:
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case AppRoutes.register:
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case AppRoutes.home:
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case AppRoutes.record:
              return MaterialPageRoute(
                builder: (_) => const MatchSetupScreen(),
              );
            case AppRoutes.recordings:
              return MaterialPageRoute(
                builder: (_) => const RecordingsListScreen(),
              );
            case AppRoutes.preview:
              final src = (settings.arguments ?? '') as String;
              return MaterialPageRoute(
                builder: (_) => VideoPreviewScreen(source: src),
              );
            case AppRoutes.matchSetup:
              return MaterialPageRoute(
                builder: (_) => const MatchSetupScreen(),
              );
            case AppRoutes.recordSession:
              return MaterialPageRoute(
                builder: (_) => const VideoScoringSessionScreen(),
              );
            default:
              return MaterialPageRoute(builder: (_) => const SplashScreen());
          }
        },
      ),
    );
  }
}
