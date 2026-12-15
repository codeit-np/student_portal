import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoController extends GetxController {
  static const _watchedKey = 'watchedVideos';
  static const _progressKey = 'videoProgress';
  final _box = GetStorage();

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
  var watchedVideoIds = <String>{}.obs;
  var videoProgress = <String, double>{}.obs;

  Duration _lastPosition = Duration.zero;
  DateTime _lastProgressSave = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void onInit() {
    super.onInit();
    final savedWatched = _box.read(_watchedKey);
    if (savedWatched is List) {
      watchedVideoIds.addAll(savedWatched.map((e) => e.toString()));
    }
    final savedProgress = _box.read(_progressKey);
    if (savedProgress is Map) {
      savedProgress.forEach((key, val) {
        final d = double.tryParse(val.toString());
        if (d != null) {
          videoProgress[key.toString()] = d.clamp(0.0, 1.0);
        }
      });
    }
  }

  bool isWatched(String rawId) {
    final id = normalizeVideoId(rawId);
    if (id.isEmpty) return false;
    return watchedVideoIds.contains(id);
  }

  double getProgress(String rawId) {
    final id = normalizeVideoId(rawId);
    if (id.isEmpty) return 0.0;
    if (watchedVideoIds.contains(id)) return 1.0;
    return videoProgress[id] ?? 0.0;
  }

  void markWatched(String rawId) {
    final id = normalizeVideoId(rawId);
    if (id.isEmpty) return;
    if (!watchedVideoIds.contains(id)) {
      watchedVideoIds.add(id);
      watchedVideoIds.refresh();
      _box.write(_watchedKey, watchedVideoIds.toList());
    }
    videoProgress[id] = 1.0;
    _box.write(_progressKey, Map<String, double>.from(videoProgress));
  }

  void toggleWatched(String rawId) {
    final id = normalizeVideoId(rawId);
    if (id.isEmpty) return;
    if (watchedVideoIds.contains(id)) {
      watchedVideoIds.remove(id);
      watchedVideoIds.refresh();
      videoProgress[id] = 0.0;
    } else {
      watchedVideoIds.add(id);
      watchedVideoIds.refresh();
      videoProgress[id] = 1.0;
    }
    _box.write(_watchedKey, watchedVideoIds.toList());
    _box.write(_progressKey, Map<String, double>.from(videoProgress));
  }

  int countWatched(List<dynamic> videos) {
    var count = 0;
    for (final v in videos) {
      final id = v.videoId?.toString() ?? '';
      if (isWatched(id)) count++;
    }
    return count;
  }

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

      if (value.playerState == PlayerState.ended &&
          currentVideoId.value.isNotEmpty) {
        markWatched(currentVideoId.value);
      }
    });

    _videoStateSub = controller.videoStateStream.listen((state) {
      if (state.position > Duration.zero) {
        _lastPosition = state.position;
        final totalMs = controller.metadata.duration.inMilliseconds;
        final id = currentVideoId.value;
        if (totalMs > 0 && id.isNotEmpty) {
          final ratio = (state.position.inMilliseconds / totalMs).clamp(0.0, 1.0);
          final prev = videoProgress[id] ?? 0.0;
          if (ratio >= 0.8) {
            markWatched(id);
          } else if (ratio > prev &&
              DateTime.now().difference(_lastProgressSave).inSeconds >= 3) {
            videoProgress[id] = ratio;
            _lastProgressSave = DateTime.now();
            _box.write(_progressKey, Map<String, double>.from(videoProgress));
          }
        }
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
