import 'dart:typed_data';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../helper/responsive_helper.dart';

class AttachmentPreview extends StatefulWidget {
  final Uint8List bytes;
  final String fileName;
  final void Function(int index) onRemove; // ✅ Accept index
  final BuildContext ctx;
  final int index; // 👈 Add index

  const AttachmentPreview({

    required this.bytes,
    required this.fileName,
    required this.onRemove,
    required this.ctx,
    required this.index,
  });

  @override
  State<AttachmentPreview> createState() => _AttachmentPreviewState();
}

class _AttachmentPreviewState extends State<AttachmentPreview> {
  VideoPlayerController? _videoController;
  bool isVideo = false;
  bool isPlaying = false;
  File? tempVideoFile;
  Uint8List? videoThumbnailBytes;
  double? imageAspectRatio;
  String? tempFilePath; // Add this field

  @override
  void initState() {
    super.initState();

    _videoController = null;
    isPlaying = false;
    tempVideoFile = null;
    videoThumbnailBytes = null;
    imageAspectRatio = null;
    tempFilePath = null;

    final ext = widget.fileName.toLowerCase();
    isVideo = ext.endsWith(".mp4") || ext.endsWith(".mov") || ext.endsWith(".avi") || ext.endsWith(".mkv");

    if (!isVideo) {
      _loadImageAspectRatio();
    }
  }


  Future<void> _loadImageAspectRatio() async {
    final codec = await ui.instantiateImageCodec(widget.bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    setState(() {
      imageAspectRatio = image.width / image.height;
    });
  }

  Future<void> _initializeAndPlayVideo() async {
    try {
      final tempDir = await getTemporaryDirectory();
       tempFilePath = "${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}_${widget.fileName}";
      tempVideoFile = await File(tempFilePath??"").writeAsBytes(widget.bytes);

      final controller = VideoPlayerController.file(tempVideoFile!);
      await controller.initialize();
      await controller.seekTo(const Duration(milliseconds: 500)); // jump ahead for thumbnail
      await controller.pause(); // keep it paused as thumbnail

      await controller.setLooping(true);
      await controller.setVolume(1.0);

      setState(() {
        _videoController = controller;
        isPlaying = false; // video is loaded but not playing
      });
    } catch (e) {
      debugPrint("Video load/play failed: $e");
    }
  }


  void _toggleVideoPlayback() async {
    if (isPlaying) {
      _videoController?.pause();
      setState(() => isPlaying = false);
    } else {
      if (_videoController == null) {
        await _initializeAndPlayVideo();
      }
      _videoController?.play();
      setState(() => isPlaying = true);
    }
  }

  @override
  void dispose() {
    _cleanupVideo();
    super.dispose();
  }

  void _cleanupVideo() async {
    try {
      await _videoController?.pause();
      await _videoController?.dispose();
      _videoController = null;

      if (tempFilePath != null) {
        final file = File(tempFilePath!);
        if (await file.exists()) {
          await file.delete();
          debugPrint("Deleted temp file: $tempFilePath");
        }
      }
    } catch (e) {
      debugPrint("Error cleaning up video: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = 160.w;
    final borderRadius = BorderRadius.circular(Responsive.padding(widget.ctx, 1));

    double aspectRatio = 16 / 9; // fallback
    if (isVideo && _videoController?.value.isInitialized == true) {
      aspectRatio = _videoController!.value.aspectRatio;
    } else if (!isVideo && imageAspectRatio != null) {
      aspectRatio = imageAspectRatio!;
    }

    return Stack(
      alignment: Alignment.topRight,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: isVideo ? _toggleVideoPlayback : null,
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: borderRadius),
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: SizedBox(
                    width: width,
                    child: AspectRatio(
                      aspectRatio: aspectRatio,
                      child: isVideo
                          ? Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_videoController != null && _videoController!.value.isInitialized && isPlaying)
                            VideoPlayer(_videoController!)
                          else if (videoThumbnailBytes != null)
                            Image.memory(
                              videoThumbnailBytes!,
                              fit: BoxFit.cover,
                            )
                          else
                            const Center(child: CircularProgressIndicator()),
                          if (!isPlaying)
                            const Icon(Icons.play_circle_fill, size: 48, color: Colors.white),
                        ],
                      )
                          : imageAspectRatio != null
                          ? Image.memory(
                        widget.bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image),
                      )
                          : const Center(child: CircularProgressIndicator()),
                    ),

                  ),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
          onTap: () async {
             _cleanupVideo();
             widget.onRemove(widget.index); // 👈 Use index
            },

    child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                  color: Colors.black, shape: BoxShape.circle),
              child: const Icon(Icons.clear, size: 24, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
