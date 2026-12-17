import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'src/app.dart';
import 'src/data/database.dart';
import 'src/data/drawing_processor.dart';
import 'src/data/narrator.dart';
import 'src/data/review.dart';
import 'src/data/store_purchases.dart';
import 'src/ui/camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Every screen is laid out for an upright phone, and a phone leaning on a
  // glass must not turn the lesson sideways.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Database and photos both live in the app documents directory, which the
  // platform backs up (SPEC §7). Nothing leaves the device.
  final environment = await AppEnvironment.load(
    database: AppDatabase(driftDatabase(name: 'hayalo')),
    photoRoot: await getApplicationDocumentsDirectory(),
  );
  runApp(
    HayaloApp(
      environment: environment,
      capture: captureWithCamera,
      processor: processInBackground,
      narrator: JustAudioNarrator(),
      purchases: StorePurchases(),
      requestReview: requestStoreReview,
    ),
  );
}
