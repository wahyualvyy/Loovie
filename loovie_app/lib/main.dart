import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization is only needed on mobile platforms
  // For web, we use REST API with Sanctum auth
  // if (!kIsWeb) {
  //   try {
  //     await Firebase.initializeApp();
  //   } catch (e) {
  //     print('Firebase init error: $e');
  //   }
  // }

  runApp(
    const ProviderScope(
      child: MoneyTrackApp(),
    ),
  );
}
