import 'package:video_player/video_player.dart';
import 'package:REPAE/widgets/thumbnail_widget.dart'; // make sure this exists
import 'package:flutter/material.dart';

class FileItemWidget extends StatefulWidget {
  final String url;
  final bool isVideo;

  const FileItemWidget({super.key, required this.url, required this.isVideo});

  @override
  State<FileItemWidget> createState() => _FileItemWidgetState();
}

class _FileItemWidgetState extends State<FileItemWidget> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _isInitialized = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.network(widget.url);
    await _controller!.initialize();
    _controller!.setLooping(true);
    await _controller!.play();
    setState(() {
      _isInitialized = true;
      _isPlaying = true;
    });
  }

  void _togglePlay() {
    if (_isPlaying) {
      _controller?.pause();
      setState(() => _isPlaying = false);
    } else {
      _controller?.play();
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVideo) {
      // Render Image
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          widget.url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
        ),
      );
    }

    // Render Video
    return GestureDetector(
      onTap: () async {
        if (!_isInitialized) {
          await _initializeVideo();
        } else {
          _togglePlay();
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _isInitialized
            ? AspectRatio(
          aspectRatio: _controller!.value.aspectRatio,
          child: VideoPlayer(_controller!),
        )
            : VideoThumbnailWidget(videoUrl: widget.url, radius: BorderRadius.circular(8)),
      ),
    );
  }
}
