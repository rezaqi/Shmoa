import 'package:get/get.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/screen/abn_home.dart';
import 'package:shimoa/screen/aboutme.dart';
import 'package:shimoa/screen/onbording.dart';
import 'package:shimoa/screen/read/cover.dart';
import 'package:shimoa/screen/read/read.dart';

final List<GetPage<dynamic>> routs = [
  GetPage(name: AppRouts.onbording, page: () => const OnBording()),
  GetPage(name: AppRouts.homeAbn, page: () => const HomeAbn()),
  GetPage(name: AppRouts.cover, page: () => const NovelCover()),
  GetPage(name: AppRouts.read, page: () => const ReadPage()),
  GetPage(name: AppRouts.aboutme, page: () => const AboutMe()),
];
