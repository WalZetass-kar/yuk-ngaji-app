import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';
import 'package:yuk_ngaji/core/router/app_router.dart';
import 'package:yuk_ngaji/core/theme/app_theme.dart';
import 'package:yuk_ngaji/core/theme/theme_provider.dart';

class YUKNGAJIApp extends ConsumerWidget {
  const YUKNGAJIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final primaryColor = ref.watch(themeColorProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(primaryColor),
      darkTheme: AppTheme.darkTheme(primaryColor),
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.textScalerOf(context).scale(1.0) > 1.5
                  ? 1.5
                  : MediaQuery.textScalerOf(context).scale(1.0),
            ),
          ),
          child: child!,
        );
      },
    );
  }
}

