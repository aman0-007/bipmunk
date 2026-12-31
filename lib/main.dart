import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/api.dart';
import 'data/bag.dart';
import 'data/session.dart';
import 'data/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final session = Session();
  final (storage, _) = await (SharedPreferences.getInstance(), session.load()).wait;
  final api = Api(session);
  runApp(BipmunkApp(api: api, bag: Bag(api, storage), settings: Settings(storage)));
}
