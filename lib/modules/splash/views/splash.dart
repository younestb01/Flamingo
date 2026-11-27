
import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/app/routes/app_routes.dart';
import 'package:flamingo/data/repositories/user_repository.dart';
import 'package:flamingo/data/repositories/recurring_debt_repository.dart';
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
        // Process recurring debts before opening Home.
        try {
          debugPrint('RECURRING DEBTS: Processing started');

          final recurringDebtRepository =
              RecurringDebtRepository();

          await recurringDebtRepository.processDueRecurringDebts();

          debugPrint('RECURRING DEBTS: Processing completed');
        } catch (e, stackTrace) {
          // Do not prevent the application from opening.
          debugPrint('RECURRING DEBTS ERROR: $e');
          debugPrint('$stackTrace');
        }

        if (!mounted) return;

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
