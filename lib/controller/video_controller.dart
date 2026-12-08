import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoController extends GetxController {
  YoutubePlayerController? _playerController;
  YoutubePlayerController? get playerController => _playerController;

  StreamSubscription<YoutubePlayerValue>? _valueSub;
  StreamSubscription<YoutubeVideoState>? _videoStateSub;

  var currentVideoId = "".obs;
  var currentVideo = Rxn<dynamic>();
  var hasError = false.obs;
  var errorMessage = "".obs;
  var isReady = false.obs;
  var isRetrying = false.obs;
  var playerVersion = 0.obs;

  Duration _lastPosition = Duration.zero;

  /// Extracts a clean 11-char YouTube video ID from either a raw ID or full URL.
  String normalizeVideoId(String rawId) {
    final trimmed = rawId.trim();
    if (trimmed.isEmpty) return "";
    return YoutubePlayerController.convertUrlToId(trimmed) ?? trimmed;
  }

  void initPlayer(
    String rawVideoId, {
    dynamic videoArg,
    int startAtSeconds = 0,
  }) {
    final videoId = normalizeVideoId(rawVideoId);
    if (videoArg != null) {
      currentVideo.value = videoArg;
    }

    _disposeCurrentController();

    currentVideoId.value = videoId;
    hasError.value = false;
    errorMessage.value = "";
    isReady.value = false;
    _lastPosition = Duration(seconds: startAtSeconds);

    if (videoId.isEmpty) {
      hasError.value = true;
      errorMessage.value = "Invalid or missing video ID.";
      playerVersion.value++;
      return;
    }

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      startSeconds: startAtSeconds > 0 ? startAtSeconds.toDouble() : null,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        mute: false,
        enableCaption: false,
      ),
      onLoadError: (loadError) {
        hasError.value = true;
        errorMessage.value =
            "Unable to load video player (${loadError.description}). Tap Retry or open in YouTube.";
        debugPrint("YouTube load error: ${loadError.description}");
      },
    );

    _valueSub = controller.stream.listen((value) {
      if (value.isReady && !isReady.value) {
        isReady.value = true;
      }

      if (value.hasError && !hasError.value) {
        hasError.value = true;
        errorMessage.value = _mapError(value.error);
        debugPrint(
          "YouTube player error (${value.error}) at ${_lastPosition.inSeconds}s for $currentVideoId",
        );
      } else if (!value.hasError &&
          hasError.value &&
          value.playerState == PlayerState.playing) {
        hasError.value = false;
        errorMessage.value = "";
      }
    });

    _videoStateSub = controller.videoStateStream.listen((state) {
      if (state.position > Duration.zero) {
        _lastPosition = state.position;
      }
    });

    _playerController = controller;
    playerVersion.value++;
  }

  String _mapError(YoutubeError error) {
    switch (error) {
      case YoutubeError.invalidParam:
        return "Invalid video parameter. Please check the video link.";
      case YoutubeError.html5Error:
        return "HTML5 player error occurred during playback.";
      case YoutubeError.videoNotFound:
        return "This video was not found or has been removed.";
      case YoutubeError.notEmbeddable:
        return "Embedded playback was interrupted. Tap Retry or open in YouTube.";
      default:
        return "Playback error occurred. Tap Retry to resume.";
    }
  }

  /// Switches to another video in-place without destroying the route or leaking controllers.
  Future<void> loadVideo(String rawVideoId, {dynamic videoArg}) async {
    final videoId = normalizeVideoId(rawVideoId);
    if (videoArg != null) {
      currentVideo.value = videoArg;
    }

    if (videoId.isEmpty) {
      hasError.value = true;
      errorMessage.value = "Invalid or missing video ID.";
      return;
    }

    if (_playerController == null || hasError.value) {
      initPlayer(videoId, videoArg: videoArg);
      return;
    }

    currentVideoId.value = videoId;
    hasError.value = false;
    errorMessage.value = "";
    _lastPosition = Duration.zero;
    _playerController!.loadVideoById(videoId: videoId);
  }

  /// Re-initializes the player from the last watched timestamp.
  Future<void> retryFromLastPosition() async {
    if (currentVideoId.value.isEmpty) return;
    isRetrying.value = true;
    final resumeSeconds = _lastPosition.inSeconds;
    initPlayer(
      currentVideoId.value,
      videoArg: currentVideo.value,
      startAtSeconds: resumeSeconds,
    );
    await Future.delayed(const Duration(milliseconds: 300));
    isRetrying.value = false;
  }

  void _disposeCurrentController() {
    _valueSub?.cancel();
    _valueSub = null;
    _videoStateSub?.cancel();
    _videoStateSub = null;

    final old = _playerController;
    _playerController = null;
    if (old != null) {
      old.close();
    }
  }

  void disposePlayer() {
    _disposeCurrentController();
    hasError.value = false;
    errorMessage.value = "";
    isReady.value = false;
    _lastPosition = Duration.zero;
  }

  @override
  void onClose() {
    _disposeCurrentController();
    super.onClose();
  }
}
