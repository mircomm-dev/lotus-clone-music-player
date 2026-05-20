/*
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/data/repos/YoutubeRepository.dart';

sealed class DownloadState {
  const DownloadState();
}

class DownloadInitial extends DownloadState {
  const DownloadInitial();
}

class DownloadLoading extends DownloadState {
  final double progress; // Value between 0.0 and 1.0
  const DownloadLoading(this.progress);
}

class DownloadSuccess extends DownloadState {
  final String filePath;
  const DownloadSuccess(this.filePath);
}

class DownloadFailure extends DownloadState {
  final String errorMessage;
  const DownloadFailure(this.errorMessage);
}

class DownloadNotifier extends Notifier<DownloadState>{

  @override
  DownloadState build() {
    return const DownloadInitial(); // Default status when first rendered
  }

  Future<void> executeDownload(String url) async {
    if (url.trim().isEmpty) {
      state = const DownloadFailure("URL target field can't be empty");
      return;
    }

    final repo = ref.read(youtubeRepository);
    state = const DownloadLoading(0.0);

    try {
      final savedPath = await repo.downloadMp3AudioFromUrl(url,
        (percentageValue) { // Emit updated progress states inside real-time sequence loop
          state = DownloadLoading(percentageValue);
        },
      );
      state = DownloadSuccess(savedPath);
    } catch (e) {
      state = DownloadFailure("Failed to resolve conversion stream error: $e");
    }
  }

  void resetState() {
    state = const DownloadInitial();
  }
}

*/