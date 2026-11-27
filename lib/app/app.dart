
import 'package:flamingo/app/bindings/initial_bindings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'translations/app_translations.dart';

class FlamingoApp extends StatelessWidget {
  const FlamingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flamingo',
      debugShowCheckedModeBanner: false,

      translations: AppTranslations(),
      locale: const Locale('ar', 'DZ'),
      fallbackLocale: const Locale('ar', 'DZ'),

      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,

      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialBinding: InitialBindings(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
