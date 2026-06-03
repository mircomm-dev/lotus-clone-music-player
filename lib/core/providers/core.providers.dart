import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/data/database/helpers/database.helper.dart';
import 'package:lotus/data/repos/database.repository.dart';
import 'package:lotus/data/repos/file-system.repository.dart';
import 'package:lotus/data/repos/youtube.repository.dart';
import 'package:lotus/domain/repoContracts/IYoutubeRepository.dart';
import 'package:lotus/domain/repoContracts/database.repo-interface.dart';
import 'package:lotus/domain/repoContracts/file-system.repo-interface.dart';
import 'package:lotus/domain/usecases/local.usecase.dart';
import 'package:lotus/domain/usecases/playlist.usecase.dart';
import 'package:lotus/domain/usecases/youtube.usecase.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

// Repositories
final databaseRepo = Provider<IDatabaseRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);

  return DatabaseRepository(dbHelper);
});

final fileSystemRepo = Provider<IFileSystemRepository>((ref) {
  return FileSystemRepository();
});

final youtubeRepository = Provider<IYoutubeRepository>((ref) {
  return YoutubeRepository();
});

// UseCases
final playlistUseCase = Provider<PlaylistUseCase>((ref) {
  final dbRepo = ref.read(databaseRepo);
  return PlaylistUseCase(dbRepo);
});

final localUseCase = Provider<LocalUseCase>((ref) {
  final dbRepo = ref.read(databaseRepo);
  final fsRepo = ref.read(fileSystemRepo);

  return LocalUseCase(dbRepo, fsRepo);
});

final youtubeUseCase = Provider<YoutubeUseCase>((ref) {
  final ytRepo = ref.read(youtubeRepository);

  return YoutubeUseCase(ytRepo);
});


