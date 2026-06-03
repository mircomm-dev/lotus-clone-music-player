import 'package:flutter/material.dart';
import 'package:lotus/core/state/HttpResourceState.dart';
import 'package:lotus/domain/entities/song.db-output.dart';
import 'package:lotus/domain/models/song.output-model.dart';

@immutable
class SearchPageState extends HttpResourceState {

  final List<SongOutputModel> songs; // this should not be final

  const SearchPageState({
    required this.songs, required super.status, super.errorMessage
  });

  factory SearchPageState.initial() {
    return const SearchPageState(
      songs: [],
      status: HttpResourceStatus.IDLE,
      errorMessage: null
    );
  }

  // TODO: replace with riverpod annotation
  SearchPageState copyWith({
    HttpResourceStatus? status,
    SearchController? keyword,
    List<SongOutputModel>? songs,
    String? errorMessage
  }) {
    return SearchPageState(
      status: status ?? this.status,
      songs: songs ?? this.songs,
      errorMessage: errorMessage ?? errorMessage
    );
  }

}