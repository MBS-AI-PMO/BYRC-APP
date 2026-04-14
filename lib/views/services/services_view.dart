import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_fonts.dart';
import '../../models/service_model.dart';
import 'widgets/service_grid_item.dart';
import 'widgets/services_hero_section.dart';
import '../../widgets/custom_gradient_appbar.dart';
import '../../widgets/custom_bottom_nav.dart';

class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomGradientAppBar(title: 'SERVICES'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Column(
          children: [
            const ServicesHeroSection(),
            const SizedBox(height: AppSizes.p24),
            Row(
              children: [
                const Icon(Icons.category_outlined, color: AppColors.primaryGreen, size: 20),
                const SizedBox(width: 10),
                Text('Available Services', style: AppFonts.sectionHeadingLarge.copyWith(fontSize: 16)),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: appServices.length,
              itemBuilder: (context, index) {
                return ServiceGridItem(service: appServices[index]);
              },
            ),
            const SizedBox(height: AppSizes.p32),
          ],
        ),
      ),
    );
  }
}
