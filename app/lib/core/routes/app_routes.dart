import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/main/dashboard_page.dart';
import '../../presentation/pages/main/classic_dashboard_page.dart';
import '../../presentation/pages/splash/splash_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/controllers/profile_controller.dart';
import '../../presentation/pages/program/program_page.dart';
import '../../presentation/controllers/program_controller.dart';
import '../../presentation/pages/kegiatan/kegiatan_page.dart';
import '../../presentation/controllers/kegiatan_controller.dart';
import '../../presentation/pages/administrator/unit_kerja_page.dart';
import '../../presentation/controllers/unit_kerja_controller.dart';
import '../../presentation/pages/administrator/jenis_spp_spm_page.dart';
import '../../presentation/controllers/jenis_spp_spm_controller.dart';
import '../../presentation/pages/administrator/syarat_kelengkapan_page.dart';
import '../../presentation/controllers/syarat_kelengkapan_controller.dart';
import '../../presentation/pages/administrator/realisasi_apbd_page.dart';
import '../../presentation/controllers/realisasi_apbd_controller.dart';
import '../../presentation/pages/administrator/realisasi_belanja_page.dart';
import '../../presentation/controllers/realisasi_belanja_controller.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String classicDashboard = '/classic-dashboard';
  static const String profile = '/profile';
  static const String program = '/program';
  static const String kegiatan = '/kegiatan';
  static const String settings = '/settings';
  static const String sp2d = '/sp2d';
  static const String spm = '/spm';
  static const String spj = '/spj';
  static const String pajak = '/pajak';
  static const String report = '/report';
  static const String unitKerja = '/unit-kerja';
  static const String jenisSppSpm = '/jenis-spp-spm';
  static const String syaratKelengkapan = '/syarat-kelengkapan';
  static const String realisasiApbd = '/realisasi-apbd';
  static const String realisasiBelanja = '/realisasi-belanja';

  static final List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => SplashPage(),
      transition: Transition.fade,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: login,
      page: () => LoginPage(),
      transition: Transition.fade,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: dashboard,
      page: () => DashboardPage(),
      transition: Transition.fade,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: classicDashboard,
      page: () => ClassicDashboardPage(),
      transition: Transition.fade,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: profile,
      page: () => ProfilePage(),
      binding: BindingsBuilder(() {
        Get.put(ProfileController(apiProvider: Get.find()));
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: program,
      page: () => ProgramPage(),
      binding: BindingsBuilder(() {
        Get.put(ProgramController(apiProvider: Get.find()));
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: kegiatan,
      page: () => KegiatanPage(),
      binding: BindingsBuilder(() {
        Get.put(KegiatanController(apiProvider: Get.find()));
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: settings,
      page: () => SettingsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: unitKerja,
      page: () => UnitKerjaPage(),
      binding: BindingsBuilder(() {
        Get.put(UnitKerjaController());
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: jenisSppSpm,
      page: () => JenisSppSpmPage(),
      binding: BindingsBuilder(() {
        Get.put(JenisSppSpmController());
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: syaratKelengkapan,
      page: () => SyaratKelengkapanPage(),
      binding: BindingsBuilder(() {
        Get.put(SyaratKelengkapanController());
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: realisasiApbd,
      page: () => RealisasiApbdPage(),
      binding: BindingsBuilder(() {
        Get.put(RealisasiApbdController());
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: realisasiBelanja,
      page: () => RealisasiBelanjaPage(),
      binding: BindingsBuilder(() {
        Get.put(RealisasiBelanjaController());
      }),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    // Placeholders for other menus pointing to Dashboard or specific pages if created
    GetPage(
      name: sp2d,
      page: () => DashboardPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: spm,
      page: () => DashboardPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: spj,
      page: () => DashboardPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: pajak,
      page: () => DashboardPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: report,
      page: () => DashboardPage(),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: unitKerja,
      page: () => PlaceholderPage('Unit Kerja'),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: jenisSppSpm,
      page: () => PlaceholderPage('Jenis SPP/SPM'),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
    GetPage(
      name: syaratKelengkapan,
      page: () => PlaceholderPage('Syarat & Kelengkapan'),
      transition: Transition.rightToLeft,
      transitionDuration: Duration(milliseconds: 300),
    ),
  ];
}

class PlaceholderPage extends StatelessWidget {
  final String title;
  const PlaceholderPage(this.title);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text('$title Coming Soon')),
      );
}

// Placeholder pages to avoid errors
class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('Settings')));
}
