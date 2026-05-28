import 'package:lotus/data/database/database.costants.dart';
import 'package:lotus/data/database/migrations/migration.base.dart';
import 'package:lotus/data/entities/playlist-song.entity.dart';
import 'package:lotus/data/entities/playlist.entity.dart';
import 'package:lotus/data/entities/song.entity.dart';
import 'package:sqflite/sqflite.dart';

class InitialSchema extends Migration {

  InitialSchema() : super(version: 1, description: "Initial database schema creation");

  @override
  Future<void> up(Database db) async {
    const integerPrimaryKeyAutoincrement = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const integerNotNull = 'INTEGER NOT NULL';
    const integer = 'INTEGER';
    const textNotNull = 'TEXT NOT NULL';
    const text = 'TEXT';

    // creates song table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.songTableName}(
        ${SongTableColumns.song_id} $integerPrimaryKeyAutoincrement,
        ${SongTableColumns.title} $textNotNull,
        ${SongTableColumns.artist} $text,
        ${SongTableColumns.duration} $integer,
        ${SongTableColumns.audio_url} $textNotNull,
        ${SongTableColumns.cover_url} $text
      )
    ''');

    // creates playlist table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.playlistTableName}(
        ${PlaylistTableColumns.playlistId} $integerPrimaryKeyAutoincrement,
        ${PlaylistTableColumns.name} $textNotNull,
        ${PlaylistTableColumns.coverUrl} $text
      )
    ''');

    // creates playlist_song table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.playlistSongTableName}(
        ${PLaylistSongTableColumns.playlistId} $integerNotNull,
        ${PLaylistSongTableColumns.songId} $integerNotNull,
        
        -- Composite pk
        PRIMARY KEY (${PLaylistSongTableColumns.playlistId}, ${PLaylistSongTableColumns.songId}),
        
        -- fk for playlist_id
        FOREIGN KEY(${PLaylistSongTableColumns.playlistId})
          REFERENCES ${DatabaseConstants.playlistSongTableName} (${PlaylistTableColumns.playlistId})
          ON DELETE CASCADE ON UPDATE CASCADE,
        
        -- fk for song_id
        FOREIGN KEY(${SongTableColumns.song_id})
          REFERENCES ${DatabaseConstants.songTableName} (${SongTableColumns.song_id})
          ON DELETE CASCADE ON UPDATE CASCADE,
      )
    ''');

    // create some test data --TODO: to be deleted later on
    await db.execute('''
      INSERT INTO TABLE ${DatabaseConstants.songTableName}(
        ${SongTableColumns.title},
        ${SongTableColumns.artist},
        ${SongTableColumns.duration},
        ${SongTableColumns.audio_url},
        ${SongTableColumns.cover_url}
      ) VALUES
      ('What do you know', 'Two doors cinema club', 1234567890, 'url_audio', 'cover_url'),
      ('Coldhearted', 'Bryce Fox', 1234567890, 'url_audio', 'cover_url'),
      ('Farther Reaches', 'Fog Lake', 1234567890, 'url_audio', 'cover_url'),
      ('Arms of Gold', 'Tape Machines e Mia Pfirman', 1234567890, 'url_audio', 'cover_url'),
      ('Colour to Colour', 'Seyr', 1234567890, 'url_audio', 'cover_url');
    ''');

    // gemini suggested to add index playlist_id + song_id but it's already a pk so we should be fine

  }
}