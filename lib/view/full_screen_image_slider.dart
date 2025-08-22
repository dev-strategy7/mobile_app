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
    }
  }

  @override
  State<FullScreenImageSlider> createState() => _FullScreenImageSliderState();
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
    for (var controller in _videoControllers.values) {
      controller.dispose();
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

  /// Build widget depending on type
  Widget _buildMediaWidget(dynamic mediaData, int index) {
    if (mediaData is FileAttachment) {
      if (_isVideo(mediaData.fileName)) {
        return _buildVideoWidget(mediaData, index);
      } else {
        try {
          final bytes = base64Decode(mediaData.fileData);
          return Image.memory(
            bytes,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
            const Icon(Icons.error, color: Colors.white, size: 50),
          );
        } catch (_) {
          return const Icon(Icons.error, color: Colors.white, size: 50);
        }
      }
    } else if (mediaData is String) {
      if (_isVideo(mediaData)) {
        return _buildVideoWidget(mediaData, index);
      } else if (mediaData.startsWith('http')) {
        return CachedNetworkImage(
          imageUrl: mediaData,
          fit: BoxFit.contain,
          placeholder: (_, __) =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
          errorWidget: (_, __, ___) =>
          const Icon(Icons.error, color: Colors.white, size: 50),
        );
      } else {
        return Image.file(
          File(mediaData),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
          const Icon(Icons.error, color: Colors.white, size: 50),
        );
      }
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
      } else if (mediaData is String && mediaData.startsWith("http")) {
        controller = VideoPlayerController.networkUrl(Uri.parse(mediaData));
      } else {
        controller = VideoPlayerController.file(File(mediaData));
      }

      controller.initialize().then((_) {
        setState(() {});
      });

      // 👇 Listen for changes in position & play/pause state
      controller.addListener(() {
        if (mounted) setState(() {});
      });

      _videoControllers[index] = controller;
    }

    String _formatDuration(Duration d) {
      String twoDigits(int n) => n.toString().padLeft(2, "0");
      final minutes = twoDigits(d.inMinutes.remainder(60));
      final seconds = twoDigits(d.inSeconds.remainder(60));
      return "$minutes:$seconds";
    }

    return controller.value.isInitialized
        ? Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Video area
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.cover, // or BoxFit.cover if you want to crop and fill
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),


        // Progress bar + time
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Text(
                _formatDuration(controller.value.position),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              Expanded(
                child: VideoProgressIndicator(
                  controller,
                  allowScrubbing: true,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  colors: VideoProgressColors(
                    playedColor: Colors.red,
                    bufferedColor: Colors.white54,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ),
              Text(
                _formatDuration(controller.value.duration),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),

        // Play / Pause button
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IconButton(
            icon: Icon(
              controller.value.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              size: 56,
              color: Colors.white,
            ),
            onPressed: () {
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            },
          ),
        ),
      ],
    )
        : const Center(
      child: CircularProgressIndicator(color: Colors.white),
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
              itemCount: widget.mediaData?.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);

                // Pause all other videos when swiping
                _videoControllers.forEach((i, controller) {
                  if (i != index && controller.value.isPlaying) {
                    controller.pause();
                  }
                });
              },

              itemBuilder: (context, index) {
                final item = widget.mediaData?[index];
                return InteractiveViewer(
                  child: _buildMediaWidget(item, index),
                );
              },
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${_currentIndex + 1} / ${widget.mediaData?.length}",
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 12,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
