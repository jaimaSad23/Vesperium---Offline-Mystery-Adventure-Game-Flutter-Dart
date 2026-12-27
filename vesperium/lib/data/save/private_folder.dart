import 'dart:io';

import 'package:flutter/services.dart';

/// The app's own folder on the device, which no other app can read.
///
/// Asked of Android directly: see MainActivity.kt. It is one question, so no
/// package is needed for it.
Future<Directory> privateFolder() async {
  const channel = MethodChannel('vesperium/files');
  final path = await channel.invokeMethod<String>('privateFolder');
  if (path == null) throw StateError('There is no private folder.');
  return Directory(path);
}
