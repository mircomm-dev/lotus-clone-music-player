class YoutubeSearchOutputQueryModel {
  final String kind;
  final String etag; // 'ETag di questa risorsa.
  final String nextPageToken;
  final String prevPageToken;
  final String regionCode;
  final YoutubePageInfo pageInfo;
  final List<YoutubeVideoItem> items;

  YoutubeSearchOutputQueryModel(this.kind, this.etag, this.nextPageToken,
      this.prevPageToken, this.regionCode, this.pageInfo, this.items);
}

class YoutubeVideoItem {
  final String kind; // Identifica il tipo di risorsa API. Il valore sarà youtube#searchResult.
  final YoutubeId id;
  final YoutubeSnippet snippet;

  YoutubeVideoItem(this.kind, this.id, this.snippet);
}

class YoutubeId {

  final String kind;

  // Se il valore della proprietà id.type è youtube#video, questa proprietà sarà presente
  // e il relativo valore conterrà l'ID utilizzato da YouTube per identificare in modo univoco un video che corrisponde alla query di ricerca.
  final String videoId;

  // Se il valore della proprietà id.type è youtube#channel,
  // questa proprietà sarà presente e il relativo valore conterrà l'ID utilizzato
  // da YouTube per identificare in modo univoco un canale che corrisponde alla query di ricerca.
  final String channelId;


  final String playlistId;

  YoutubeId(this.kind, this.videoId, this.channelId, this.playlistId);
}

class YoutubeSnippet {
  final String title;
  final String channelId;
  final DateTime publishedAt;
  final String description;
  final String channelTitle;
  final String liveBroadcastContent;

  YoutubeSnippet(
      this.title,
      this.channelId,
      this.publishedAt,
      this.description,
      this.channelTitle,
      this.liveBroadcastContent);
}

class YoutubePageInfo {
  final int totalResults;
  final int resultsPerPage;

  YoutubePageInfo(this.totalResults, this.resultsPerPage);
}