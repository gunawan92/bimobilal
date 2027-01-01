import 'dart:io';

import 'local_storage_repository.dart';

LocalStorageRepository createPlatformLocalStorageRepository() => FileLocalStorageRepository(Directory('kids_coloring_sessions'));
