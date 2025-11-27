import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../model/absent_of_activity_model.dart';

class FullScreenImageSlider extends StatefulWidget {
  List<dynamic>? mediaData;
  int? initialIndex;
  bool isBase64 = false;

  FullScreenImageSlider(
      LinkedHashMap<dynamic, dynamic>? args, {
        Key? key,
        this.mediaData,
        this.initialIndex,
      }) : super(key: key) {
    if (args != null) {
      if (args.containsKey("images")) {
        mediaData = args['images'];
      }
      if (args.containsKey("index")) {
        initialIndex = args['index'];
      }
      if (args.containsKey("isBase64")) {
        isBase64 = args['isBase64'] ?? false;
      }
    }
  }

  @override
  State<FullScreenImageSlider> createState() =>
      _FullScreenImageSliderState();
}

class _FullScreenImageSliderState extends State<FullScreenImageSlider> {
  late PageController _pageController;
  late int _currentIndex;

  final Map<int, VideoPlayerController> _videoControllers = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex ?? 0;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var c in _videoControllers.values) {
      c.dispose();
    }
    super.dispose();
  }


  bool _isVideo(String fileName) {
    final lower = fileName.toLowerCase();
    return lower.endsWith(".mp4") ||
        lower.endsWith(".mov") ||
        lower.endsWith(".avi") ||
        lower.endsWith(".mkv");
  }


  String _normalizeUrl(String raw) {
    if (raw.startsWith("http")) return raw;
    if (raw.contains("base64")) return raw;
    return "https://portail.groupstrategy7.com$raw";
  }


  Widget _buildMediaWidget(dynamic mediaData, int index) {
    // 1️⃣ Case: FileAttachment (base64 or file)
    if (mediaData is FileAttachment) {
      if (_isVideo(mediaData.fileName)) {
        return _buildVideoWidget(mediaData, index);
      }

      try {
        final bytes = base64Decode(mediaData.fileData);
        return Image.memory(
          bytes,
          fit: BoxFit.contain,
        );
      } catch (_) {
        return const Icon(Icons.error, color: Colors.white, size: 50);
      }
    }


    if (mediaData is String) {
      // Base64?
      if (mediaData.contains("base64") || mediaData.length > 5000) {
        try {
          return Image.memory(
            base64Decode(mediaData.split(",").last),
            fit: BoxFit.contain,
          );
        } catch (_) {
          return const Icon(Icons.error, color: Colors.white, size: 50);
        }
      }

      final url = _normalizeUrl(mediaData);

      // Video
      if (_isVideo(url)) {
        return _buildVideoWidget(url, index);
      }

      // Image
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        placeholder: (_, __) =>
        const Center(child: CircularProgressIndicator(color: Colors.white)),
        errorWidget: (_, __, ___) =>
        const Icon(Icons.error, color: Colors.white, size: 50),
      );
    }

    return const Icon(Icons.error, color: Colors.white, size: 50);
  }

  Widget _buildVideoWidget(dynamic mediaData, int index) {
    VideoPlayerController controller;

    if (_videoControllers.containsKey(index)) {
      controller = _videoControllers[index]!;
    } else {
      if (mediaData is FileAttachment) {
        final bytes = base64Decode(mediaData.fileData);
        final file = File("${Directory.systemTemp.path}/${mediaData.fileName}")
          ..writeAsBytesSync(bytes);
        controller = VideoPlayerController.file(file);
      } else if (mediaData is String) {
        final url = _normalizeUrl(mediaData);
        controller = VideoPlayerController.networkUrl(Uri.parse(url));
      } else {
        return const Icon(Icons.error, color: Colors.white, size: 50);
      }

      controller.initialize().then((_) {
        if (mounted) setState(() {});
      });

      controller.addListener(() {
        if (mounted) setState(() {});
      });

      _videoControllers[index] = controller;
    }

    if (!controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    String _fmt(Duration d) {
      return "${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}";
    }

    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),

        // Progress bar + time
        Row(
          children: [
            const SizedBox(width: 12),
            Text(_fmt(controller.value.position),
                style: const TextStyle(color: Colors.white)),
            Expanded(
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
              ),
            ),
            Text(_fmt(controller.value.duration),
                style: const TextStyle(color: Colors.white)),
            const SizedBox(width: 12),
          ],
        ),

        // Play/Pause Button
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            icon: Icon(
              controller.value.isPlaying
                  ? Icons.pause_circle
                  : Icons.play_circle,
              size: 60,
              color: Colors.white,
            ),
            onPressed: () => controller.value.isPlaying
                ? controller.pause()
                : controller.play(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.mediaData?.length ?? 0,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);

                // Pause all videos except current
                _videoControllers.forEach((i, c) {
                  if (i != index && c.value.isPlaying) c.pause();
                });
              },
              itemBuilder: (context, index) {
                final mediaItem = widget.mediaData?[index];
                return InteractiveViewer(
                  child: _buildMediaWidget(mediaItem, index),
                );
              },
            ),

            Positioned(
              left: 12,
              top: MediaQuery.of(context).padding.top + 12,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            Positioned(
              right: 12,
              top: MediaQuery.of(context).padding.top + 12,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${_currentIndex + 1} / ${widget.mediaData?.length ?? 0}",
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
