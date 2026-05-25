import 'package:flutter/material.dart';
import '../../utils/app_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_sizes.dart';
import 'widgets/hero_section.dart';
import 'widgets/service_card.dart';
import 'widgets/footer_section.dart';
import '../services/service_details_view.dart';
import '../main/main_view.dart';
import '../../data/services/content_api_service.dart';
import '../../models/service_model.dart';
import '../../widgets/custom_gradient_appbar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ContentApiService _contentApiService = ContentApiService();
  Stream<List<ServiceModel>> _homeServicesStream = const Stream.empty();

  @override
  void initState() {
    super.initState();
    _homeServicesStream = _servicesStream();
  }

  Stream<List<ServiceModel>> _servicesStream() async* {
    yield await _loadHomeServices();
    while (mounted) {
      await Future.delayed(const Duration(seconds: 8));
      if (!mounted) break;
      yield await _loadHomeServices();
    }
  }

  Future<List<ServiceModel>> _loadHomeServices() async {
    try {
      final response = await _contentApiService.getPublicServices();
      final dynamic dataNode = response['data'];
      final dynamic rawServices = response['services'] ??
          (dataNode is Map<String, dynamic> ? dataNode['services'] : null) ??
          (dataNode is Map<String, dynamic> ? dataNode['data'] : null) ??
          (dataNode is List ? dataNode : null);

      if (rawServices is! List) {
        return const <ServiceModel>[];
      }

      final merged = <ServiceModel>[];
      for (int i = 0; i < rawServices.length; i++) {
        if (rawServices[i] is! Map) continue;
        final service = (rawServices[i] as Map).cast<String, dynamic>();
        final apiTitle = (service['title'] ?? service['name'] ?? '').toString().trim();
        final apiExcerpt = (service['excerpt'] ?? service['description'] ?? '').toString().trim();
        if (apiTitle.isEmpty && apiExcerpt.isEmpty) continue;

        final icon = i < appServices.length
            ? appServices[i].icon
            : Icons.miscellaneous_services_outlined;

        merged.add(
          ServiceModel(
            identifier: (service['slug'] ?? service['id'])?.toString(),
            serviceType: (service['service_type'] ?? '').toString(),
            title: apiTitle,
            subtitle: apiExcerpt,
            icon: icon, // keep existing icon style
            headerImage: i < appServices.length ? appServices[i].headerImage : null,
            description: i < appServices.length ? appServices[i].description : '',
            helpPoints: i < appServices.length ? appServices[i].helpPoints : const [],
          ),
        );
      }

      return merged;
    } catch (e) {
      debugPrint('Home services API parse error: $e');
      return const <ServiceModel>[];
    }
  }

  void _openServicesTab({bool scrollToAllServices = false}) {
    final mainView = MainView.stateOf(context);
    if (mainView != null) {
      mainView.openServicesTab(scrollToAllServices: scrollToAllServices);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CustomGradientAppBar(title: 'HOME'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeroSection(onGetStartedTap: () => _openServicesTab(scrollToAllServices: true)),
            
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
                    onPressed: () => _openServicesTab(scrollToAllServices: true),
                    child: const Text('View All', style: AppFonts.viewAllAction),
                  ),
                ],
              ),
            ),

            // Services List (dynamic title/excerpt, static icon/design)
            StreamBuilder<List<ServiceModel>>(
              stream: _homeServicesStream,
              initialData: const <ServiceModel>[],
              builder: (context, snapshot) {
                final services = snapshot.data ?? const <ServiceModel>[];
                if (services.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: services
                      .map(
                        (service) => ServiceCard(
                          title: service.title,
                          subtitle: service.subtitle,
                          icon: service.icon,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ServiceDetailsView(service: service)),
                            );
                          },
                        ),
                      )
                      .toList(),
                );
              },
            ),

            const FooterSection(),
          ],
        ),
      ),
    );
  }
}
