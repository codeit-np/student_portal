import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoController extends GetxController {
  YoutubePlayerController? _playerController;
  YoutubePlayerController? get playerController => _playerController;

  var currentVideoId = "".obs;
  var currentVideo = Rxn<dynamic>();
  var hasError = false.obs;
  var errorCode = 0.obs;
  var errorMessage = "".obs;
  var isReady = false.obs;
  var isRetrying = false.obs;
  var playerVersion = 0.obs;

  Duration _lastPosition = Duration.zero;
  int _seekToOnReadySeconds = 0;

  /// Extracts a clean 11-char YouTube video ID from either a raw ID or full URL.
  String normalizeVideoId(String rawId) {
    final trimmed = rawId.trim();
    if (trimmed.isEmpty) return "";
    return YoutubePlayer.convertUrlToId(trimmed) ?? trimmed;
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
    errorCode.value = 0;
    errorMessage.value = "";
    isReady.value = false;
    _lastPosition = Duration(seconds: startAtSeconds);
    _seekToOnReadySeconds = startAtSeconds;

    if (videoId.isEmpty) {
      hasError.value = true;
      errorMessage.value = "Invalid or missing video ID.";
      playerVersion.value++;
      return;
    }

    final controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        forceHD: false,
        enableCaption: false,
        controlsVisibleAtStart: true,
        hideThumbnail: true,
        useHybridComposition: true,
        startAt: startAtSeconds,
      ),
    );

    controller.addListener(_onPlayerUpdate);
    _playerController = controller;
    playerVersion.value++;
  }

  void _onPlayerUpdate() {
    final controller = _playerController;
    if (controller == null) return;

    final value = controller.value;

    if (value.isReady && !isReady.value) {
      isReady.value = true;
      if (_seekToOnReadySeconds > 0) {
        controller.seekTo(Duration(seconds: _seekToOnReadySeconds));
        _seekToOnReadySeconds = 0;
      }
    }

    if (value.position > Duration.zero) {
      _lastPosition = value.position;
    }

    if (value.hasError && !hasError.value) {
      hasError.value = true;
      errorCode.value = value.errorCode;
      errorMessage.value = _mapErrorCode(value.errorCode);
      debugPrint(
        "YouTube player error (${value.errorCode}) at ${_lastPosition.inSeconds}s for $currentVideoId",
      );
    } else if (!value.hasError && hasError.value && value.isPlaying) {
      hasError.value = false;
      errorCode.value = 0;
      errorMessage.value = "";
    }
  }

  String _mapErrorCode(int code) {
    switch (code) {
      case 2:
        return "Invalid video parameter. Please check the video link.";
      case 5:
        return "HTML5 player error occurred during playback.";
      case 100:
        return "This video was not found or has been removed.";
      case 101:
      case 150:
      case 153:
        return "Embedded playback was interrupted (code $code). Tap Retry or open in YouTube.";
      default:
        return "Playback error occurred (code $code). Tap Retry to resume.";
    }
  }

  /// Switches to another video in-place without destroying the route or leaking controllers.
  void loadVideo(String rawVideoId, {dynamic videoArg}) {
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
    errorCode.value = 0;
    errorMessage.value = "";
    _lastPosition = Duration.zero;
    _seekToOnReadySeconds = 0;
    _playerController!.load(videoId);
  }

  /// Re-initializes the WebView player from the last watched timestamp.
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
    final old = _playerController;
    _playerController = null;
    if (old != null) {
      old.removeListener(_onPlayerUpdate);
      try {
        old.pause();
      } catch (_) {}
      old.dispose();
    }
  }

  void disposePlayer() {
    _disposeCurrentController();
    hasError.value = false;
    errorCode.value = 0;
    errorMessage.value = "";
    isReady.value = false;
    _lastPosition = Duration.zero;
    _seekToOnReadySeconds = 0;
  }

  @override
  void onClose() {
    _disposeCurrentController();
    super.onClose();
  }
}
