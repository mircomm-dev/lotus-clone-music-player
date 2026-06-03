import 'dart:convert';
import 'dart:io';

import 'package:lotus/@mockDb/mock.constants.dart';
import 'package:lotus/data/database/helpers/database.helper.dart';
import 'package:lotus/domain/entities/playlist.db-output.dart';
import 'package:lotus/domain/entities/song.db-output.dart';
import 'package:lotus/domain/models/playlist.output-model.dart';
import 'package:lotus/domain/models/song.output-model.dart';
import 'package:lotus/domain/repoContracts/database.repo-interface.dart';

class DatabaseRepository extends IDatabaseRepository {
  final DatabaseHelper dbHelper;
  final String mockBasePath = "package:lotus/@mockDb/";

  DatabaseRepository(this.dbHelper);

  @override
  Future<PlaylistOutputModels> getRecentPlaylists() async {
    var input = await File(mockBasePath + MockConstants.getRecentPlaylists).readAsString();

    final List<Map<String, dynamic>> decodedJson = jsonDecode(input);
    List<PlaylistDbOutput> dbOutputDto = decodedJson.map((item) => PlaylistDbOutput.fromJson(item)).toList();

    return PlaylistDbOutput.toPlaylistOutputModelList(dbOutputDto);
  }

  @override
  Future<SongOutputModelList> getRecentSongs() async {
    var input = await File(mockBasePath + MockConstants.getRecentSongs).readAsString();

    final List<Map<String, dynamic>> decodedJson = jsonDecode(input);
    List<SongDbOutput> dbOutputDto = decodedJson.map((item) => SongDbOutput.fromJson(item)).toList();

    return SongDbOutput.toSongOutputModelList(dbOutputDto);
  }
}