import 'dart:async';
import 'dart:io';

abstract interface class LocalStorageRepository {
  Future<String?> read(String key);
  Future<List<String>> listKeys({String? prefix});
  Future<void> writeAtomically(String key, String value);
  Future<void> delete(String key);
}

final class InMemoryLocalStorageRepository implements LocalStorageRepository {
  final Map<String, String> _values = <String, String>{};
  Future<void> _queue = Future<void>.value();

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<List<String>> listKeys({String? prefix}) async => _values.keys.where((key) => prefix == null || key.startsWith(prefix)).toList(growable: false);

  @override
  Future<void> writeAtomically(String key, String value) {
    final operation = _queue.then<void>((_) {
      _values[key] = value;
    });
    _queue = operation;
    return operation;
  }

  @override
  Future<void> delete(String key) {
    final operation = _queue.then<void>((_) {
      _values.remove(key);
    });
    _queue = operation;
    return operation;
  }
}

final class FileLocalStorageRepository implements LocalStorageRepository {
  const FileLocalStorageRepository(this.directory);
  final Directory directory;
  static Future<void> _writeQueue = Future<void>.value();

  @override
  Future<String?> read(String key) async {
    final file = File('${directory.path}${Platform.pathSeparator}$key.json');
    final temp = File('${file.path}.tmp');
    final backup = File('${file.path}.bak');
    if (await file.exists()) return file.readAsString();
    if (await temp.exists()) return temp.readAsString();
    if (await backup.exists()) return backup.readAsString();
    return null;
  }

  @override
  Future<List<String>> listKeys({String? prefix}) async {
    if (!await directory.exists()) return const <String>[];
    final keys = <String>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      final name = entity.uri.pathSegments.last.substring(0, entity.uri.pathSegments.last.length - 5);
      if (prefix == null || name.startsWith(prefix)) keys.add(name);
    }
    keys.sort();
    return List<String>.unmodifiable(keys);
  }

  @override
  Future<void> writeAtomically(String key, String value) async {
    final operation = _writeQueue.then<void>((_) async {
      await directory.create(recursive: true);
      final file = File('${directory.path}${Platform.pathSeparator}$key.json');
      final temp = File('${file.path}.tmp');
      final backup = File('${file.path}.bak');
      await temp.writeAsString(value, flush: true);
      if (await file.exists()) await file.copy(backup.path);
      await temp.rename(file.path);
    });
    _writeQueue = operation;
    await operation;
  }

  @override
  Future<void> delete(String key) async {
    final operation = _writeQueue.then<void>((_) async {
      final file = File('${directory.path}${Platform.pathSeparator}$key.json');
      if (await file.exists()) await file.delete();
    });
    _writeQueue = operation;
    await operation;
  }
}
