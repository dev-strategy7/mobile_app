import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:http/http.dart' as http;


class VideoThumbnailWidget extends StatefulWidget {
  final String videoUrl;
  final BorderRadiusGeometry radius;

   VideoThumbnailWidget({super.key, required this.videoUrl, required this.radius});

  @override
  State<VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<VideoThumbnailWidget> {
  Uint8List? _thumbnailBytes;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    loadThumbnail();
  }


  Future<void> loadThumbnail() async {
    try {
      // 1. Download video to temp file
      final response = await http.get(Uri.parse(widget.videoUrl));
      if (response.statusCode != 200) {
        throw Exception("Failed to download video");
      }

      final tempDir = await getTemporaryDirectory();
      final tempVideoPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';

      final tempFile = File(tempVideoPath);
      await tempFile.writeAsBytes(response.bodyBytes);

      // 2. Generate thumbnail from local file
      final bytes = await VideoThumbnail.thumbnailData(
        video: tempFile.path,
        imageFormat: ImageFormat.PNG,
        maxWidth: 128,
        timeMs: 500,
        quality: 75,
      );

      if (!mounted) return;

      if (bytes != null) {
        setState(() => _thumbnailBytes = bytes);
      } else {
        setState(() => _isError = true);
      }

      // 3. Optional: clean up the temp file after thumbnail is generated
      await tempFile.delete();
    } catch (e) {
      debugPrint("Thumbnail load failed: $e");
      if (mounted) setState(() => _isError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isError) {
      return _errorWidget();
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        if (_thumbnailBytes != null)
          ClipRRect(
              borderRadius:widget.radius ,
              child: Image.memory(_thumbnailBytes!, width: 70, height: 70, fit: BoxFit.cover))
        else
          ClipRRect(
            borderRadius:widget.radius ,
            child: Container(
              width: 70,
              height: 70,
              color: Colors.grey[300],
              child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            ),
          ),
        const CircleAvatar(
          radius: 14,
          backgroundColor: Colors.orange,
          child: Icon(Icons.play_arrow, size: 16, color: Colors.white),
        ),
      ],
    );
  }

  Widget _errorWidget() {
    return Container(
      width: 70,
      height: 70,
      color: Colors.grey[300],
      child: const Icon(Icons.broken_image, color: Colors.red),
    );
  }
}
