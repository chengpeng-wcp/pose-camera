import 'package:flutter/material.dart';

import '../features/album/data/album_store.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AlbumStore.init();
  runApp(const PoseDuckApp());
}
