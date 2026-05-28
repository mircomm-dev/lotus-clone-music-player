import 'package:lotus/data/database/database.costants.dart';
import 'package:lotus/data/entities/playlist-song.entity.dart';
import 'package:lotus/data/entities/song.entity.dart';
import 'package:lotus/data/repos/database.repository.dart';
import 'package:sqflite/sqflite.dart';

class SongsRepository extends DatabaseRepository {
  // final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /*
    TODO: should save to db the current playlist I was listening and the song
    in that case, everytime I open the app this repo called by the music player fetches the last playlist listened and continues with the song
  *    */
  // getPlaylistsSong() async {
  //   await pickAudioFile();
  // }

  Future<List<SongEntity>> getSongsByPlaylistId(int playlistId) async {
    final db = await dbHelper.database;
    String query = '''
      SELECT s.* FROM ${DatabaseConstants.songTableName} s
        JOIN ${DatabaseConstants.playlistSongTableName} ps 
          ON ps.${PLaylistSongTableColumns.songId} = s.${SongTableColumns.song_id}
        WHERE ps.${PLaylistSongTableColumns.playlistId} = ?
    ''';
    // -- ORDER BY ps.${PLaylistSongTableColumns.positionOrder}

    final dbOutput = await db.rawQuery(query, [playlistId]);
    final response = dbOutput.map((item) => SongEntity.fromJson(item)).toList();
    // TODO: it should be remapped to an object of the domain layer. We can't have dependencies from the data layer inside the domain one
    return response;
  }
}