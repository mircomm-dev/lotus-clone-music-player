import 'package:lotus/data/database/database.costants.dart';
import 'package:lotus/data/entities/playlist.entity.dart';
import 'package:lotus/data/repos/database.repository.dart';

class PlaylistRepository extends DatabaseRepository {

   Future<List<PlaylistEntity>> getSongsByPlaylistId(int playlistId) async {
     final db = await dbHelper.database;
     final dbOutput = await db.rawQuery('SELECT p.* FROM ${DatabaseConstants.playlistTableName} p;');
     return dbOutput.map((item) => PlaylistEntity.fromJson(item)).toList();
  }

}