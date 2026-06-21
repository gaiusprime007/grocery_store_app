import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/routes/routes.dart';
import 'package:grocery_store_app/features/auth/views/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      //route config
      initialRoute: RouteNames.splashScreen,
      getPages: AppRoutes.appRoutes,
      home: SplashScreen(),

      //ThemeConfig
      themeMode: ThemeMode.system,

      //system
      debugShowCheckedModeBanner: false,
    );
  }
}
