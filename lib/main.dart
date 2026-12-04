import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orbit_investment_tracker/app.dart';
import 'package:orbit_investment_tracker/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await initDependencies();

  runApp(const OrbitApp());
}
