import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/providers.dart';
import 'core/services/firebase_service.dart';
import 'core/services/hive_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/supabase_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Missing .env just means AI + optional Supabase stay disabled.
  }

  final hive = HiveService();
  await hive.init();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
  } catch (_) {
    // Not configured yet (see README). The app falls back to guest mode.
  }

  final notifications = NotificationService();
  await notifications.init();

  final supabase = SupabaseService();
  try {
    await supabase.init();
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hive),
        supabaseServiceProvider.overrideWithValue(supabase),
        notificationServiceProvider.overrideWithValue(notifications),
        firebaseServiceProvider
            .overrideWithValue(FirebaseService(available: firebaseReady)),
      ],
      child: const DormyApp(),
    ),
  );
}
