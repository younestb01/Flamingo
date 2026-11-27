
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../app/theme/app_colors.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background,title: Text("Flamingo"),centerTitle: true,),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
children: [
              // App Logo
              Lottie.asset('assets/images/flamingo.json',height: 200,width:200),

              _buildSectionTitle('نبذة عن التطبيق'),

              _buildDescription(
                'Flamingo هو تطبيق مصمم لتسهيل إدارة المعاملات '
                'المالية وتنظيم الحسابات اليومية، حيث يساعدك على '
                'إدارة الزبائن ومتابعة الديون والتسديدات، مع توفير '
                'كشف حساب مفصل لكل زبون. يهدف التطبيق إلى توفير '
                'تجربة بسيطة وعملية تساعدك على تنظيم أعمالك '
                'وتوفير الوقت والجهد.',
              ),

              const SizedBox(height: 25),

              _buildSectionTitle('مميزات التطبيق'),

              _buildFeature(
                Icons.people_alt_rounded,
                'إدارة الزبائن',
                'إضافة الزبائن وتنظيم معلوماتهم وبيانات الاتصال الخاصة بهم.',
              ),

              _buildFeature(
                Icons.account_balance_wallet_rounded,
                'إدارة الديون',
                'تسجيل الديون ومتابعة المبالغ المستحقة لكل زبون.',
              ),

              _buildFeature(
                Icons.payments_rounded,
                'تسجيل التسديدات',
                'تسجيل المدفوعات ومتابعة المبالغ التي تم تسديدها.',
              ),

              _buildFeature(
                Icons.autorenew_rounded,
                'الديون الشهرية الثابتة',
                'إنشاء ديون شهرية تلقائياً دون الحاجة إلى تسجيلها يدوياً كل شهر.',
              ),

              _buildFeature(
                Icons.receipt_long_rounded,
                'كشف الحساب',
                'عرض جميع العمليات المالية والرصيد خلال فترة زمنية محددة.',
              ),

              _buildFeature(
                Icons.picture_as_pdf_rounded,
                'تصدير التقارير',
                'إمكانية استخراج كشوف الحساب بصيغة PDF.',
              ),

              const SizedBox(height: 25),

              _buildSectionTitle('مصمم ومطور التطبيق'),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor:
                          AppColors.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.person_rounded,
                        size: 38,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'يونس تبحريتي',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'مصمم ومطور تطبيق Flamingo',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Text(
                'Flamingo © 2026',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),

          

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDescription(String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.lightBlue,
        ),
      ),
      child: Text(
        description,
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontSize: 14,
          height: 1.9,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildFeature(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 23,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
