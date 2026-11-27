
import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/app/routes/app_routes.dart';
import 'package:flamingo/data/repositories/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  final UserRepository _userRepository = Get.find<UserRepository>();

  @override
  void initState() {
    super.initState();
    checkingRegistration();
  }

  Future<void> checkingRegistration() async {
    debugPrint('SPLASH: Started');

    try {
      final isRegistered =
          await _userRepository.isUserRegistered();

      debugPrint('SPLASH: Registered = $isRegistered');

      if (!mounted) return;

      if (isRegistered) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.registrationApp);
      }
    } catch (e, stackTrace) {
      debugPrint('SPLASH ERROR: $e');
      debugPrint('$stackTrace');

      if (mounted) {
        Get.offAllNamed(AppRoutes.registrationApp);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flutter_dash,
              size: 85,
              color: AppColors.primary,
            ),
            SizedBox(height: 15),
            Text(
              'Flamingo',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              color: AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
