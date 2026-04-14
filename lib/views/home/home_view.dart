import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/hero_section.dart';
import 'widgets/service_card.dart';
import 'widgets/footer_section.dart';
import '../services/services_view.dart';
import '../services/service_details_view.dart';
import '../../models/service_model.dart';
import '../../widgets/custom_gradient_appbar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomGradientAppBar(title: 'HOME'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HeroSection(),
            
            // Our Services Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   const Text(
                    'Our Services',
                    style: AppFonts.sectionHeadingLarge,
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ServicesView()),
                      );
                    },
                    child: const Text('View All', style: AppFonts.viewAllAction),
                  ),
                ],
              ),
            ),

            // Services List
            ...appServices.map((service) => ServiceCard(
              title: service.title,
              subtitle: service.subtitle,
              icon: service.icon,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ServiceDetailsView(service: service)),
                );
              },
            )),

            const FooterSection(),
          ],
        ),
      ),
    );
  }
}
