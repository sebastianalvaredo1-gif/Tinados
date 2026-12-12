import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'config.dart';
part 'store.dart';
part 'widgets.dart';
part 'start_page.dart';
part 'documents_page.dart';
part 'home_page.dart';
part 'detail_page.dart';
part 'license_page.dart';
part 'admin_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  runApp(MaquetaApp(store: store));
}

class MaquetaApp extends StatelessWidget {
  final AppStore store;
  const MaquetaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'miMaqueta',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: kFont,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: StartPage(store: store),
    );
  }
}
