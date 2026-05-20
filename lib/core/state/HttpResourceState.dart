import 'package:flutter/cupertino.dart';

enum HttpResourceStatus {
  IDLE, LOADING, FAILED, COMPLETED
}

@immutable
class HttpResourceState {

  final HttpResourceStatus status;
  final String? errorMessage;

  bool get isIdle => status == HttpResourceStatus.IDLE;
  bool get isLoading => status == HttpResourceStatus.LOADING;
  bool get isFailed => status == HttpResourceStatus.FAILED;
  bool get isCompleted => status == HttpResourceStatus.COMPLETED;

  const HttpResourceState ({
    required this.status,
    this.errorMessage
  });

  factory HttpResourceState.initial() {
    return HttpResourceState(
      status: HttpResourceStatus.IDLE,
      errorMessage: null
    );
  }
}