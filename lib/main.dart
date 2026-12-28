import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/controller/read/audio_controller.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/core/services/services.dart';
import 'package:shimoa/core/theme/app_theme.dart';
import 'package:shimoa/data/repository/novels_repository.dart';
import 'package:shimoa/rout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  Platform.isAndroid
      ? await Firebase.initializeApp(
          options: const FirebaseOptions(
              apiKey: "AIzaSyD71RozJzUTSN0q8tHafwtsGnG8Sff-Hi4",
              appId: "1:142892875524:android:2778032e997f1c31519a51",
              messagingSenderId: "142892875524",
              projectId: "christian-novels"))
      : await Firebase.initializeApp();
  await initialServices();
  Get.put(LibraryController(
      FirestoreNovelsRepository(), Get.find<MyServices>().sharedPref));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seenOnbording =
        Get.find<MyServices>().sharedPref.getString("step") == "2";
    return ChangeNotifierProvider(
      create: (_) => AudioNovelController(),
      child: GetMaterialApp(
        title: "شموع",
        debugShowCheckedModeBanner: false,
        locale: const Locale("ar"),
        supportedLocales: const [Locale("ar")],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildAppTheme(),
        initialRoute: seenOnbording ? AppRouts.homeAbn : AppRouts.onbording,
        getPages: routs,
      ),
    );
  }
}
