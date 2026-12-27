import 'dart:convert';
import 'dart:io';

import 'package:vesperium/data/save/early_save.dart';
import 'package:vesperium/data/save/save_repository.dart';

/// Keeps the game in files, so that the app can be stopped at any moment
/// without losing more than the last action.
///
/// A new save is written beside the old one and read back before it takes its
/// place. Between any two steps, `save.json` or `save.bak.json` is whole.
final class FileSaveRepository implements SaveRepository {
  FileSaveRepository(this._folder, {this._early});

  static const String latestName = 'save.json';
  static const String backupName = 'save.bak.json';
  static const String draftName = 'save.tmp';

  final Future<Directory> Function() _folder;
  EarlySave? _early;

  Future<File> _file(String name) async {
    final folder = await _folder();
    return File('${folder.path}${Platform.pathSeparator}$name');
  }

  /// The text of [file], or null if there is no such file.
  ///
  /// Bytes that are not text are replaced: a damaged save must not look like
  /// a failure of the storage itself.
  static Future<String?> _textOf(File file) async => file.existsSync()
      ? utf8.decode(await file.readAsBytes(), allowMalformed: true)
      : null;

  @override
  Future<String?> read() async {
    final latest = await _textOf(await _file(latestName));
    if (latest != null) return latest;
    // With a backup, the app was stopped between two steps of writing.
    final backup = await _file(backupName);
    return backup.existsSync() ? null : _early?.read();
  }

  @override
  Future<String?> readBackup() async => _textOf(await _file(backupName));

  @override
  Future<void> write(String save) async {
    final draft = await _file(draftName);
    final latest = await _file(latestName);
    final backup = await _file(backupName);
    await draft.parent.create(recursive: true);
    await draft.writeAsString(save, flush: true);
    if (await _textOf(draft) != save) {
      throw FileSystemException('The save was not written whole', draft.path);
    }
    if (latest.existsSync()) await latest.rename(backup.path);
    await draft.rename(latest.path);

    final early = _early;
    _early = null;
    await early?.remove();
  }

  @override
  Future<void> setAside(String reason, {required bool backupToo}) async {
    for (final name in [latestName, if (backupToo) backupName]) {
      final file = await _file(name);
      if (file.existsSync()) await file.rename('${file.path}.$reason');
    }
    if (!backupToo) return;
    final early = _early;
    if (await early?.read() case final save?) {
      final kept = await _file('$latestName.$reason');
      await kept.parent.create(recursive: true);
      if (!kept.existsSync()) await kept.writeAsString(save, flush: true);
      await early?.remove();
    }
    _early = null;
  }
}
