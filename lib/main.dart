import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:microfox_doc/controller/swagger_controller.dart';
import 'package:microfox_doc/page/api_page.dart';
import 'package:microfox_doc/utils.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final swaggerController = Get.put(SwaggerController());
  swaggerController.fetchSwaggerJson();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      showSemanticsDebugger: false,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(),
        useMaterial3: false,
      ),
      navigatorKey: navigatorKey,
      home: ApiPage(),
    );
  }
}
