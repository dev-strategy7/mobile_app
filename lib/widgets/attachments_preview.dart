import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import '../helper/responsive_helper.dart';

class AttachmentPreview extends StatelessWidget {
  final Uint8List bytes;
  final String fileName;
  final void Function(int index) onRemove;
  final BuildContext ctx;
  final int index;

  const AttachmentPreview({
    super.key,
    required this.bytes,
    required this.fileName,
    required this.onRemove,
    required this.ctx,
    required this.index,
  });

  bool get isVideo {
    final ext = fileName.toLowerCase();
    return ext.endsWith(".mp4") ||
        ext.endsWith(".mov") ||
        ext.endsWith(".avi") ||
        ext.endsWith(".mkv");
  }

  Future<File> _writeTempFile() async {
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/$fileName");
    if (!await file.exists()) {
      await file.writeAsBytes(bytes);
    }
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final width = 100.w;
    final borderRadius = BorderRadius.circular(Responsive.padding(ctx, 1));

    return Stack(
      alignment: Alignment.topRight,
      children: [
        Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 1, // keep all previews square
                child: isVideo
                    ? FutureBuilder<File>(
                  future: _writeTempFile(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.done) {
                      // You can improve this with video thumbnail packages
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            color: Colors.black12,
                            child: const Center(
                              child: Icon(Icons.videocam,
                                  size: 50, color: Colors.black45),
                            ),
                          ),
                          const Align(
                            alignment: Alignment.center,
                            child: Icon(Icons.play_circle_fill,
                                size: 40, color: Colors.white),
                          ),
                        ],
                      );
                    }
                    return const Center(
                        child: CircularProgressIndicator());
                  },
                )
                    : Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: () => onRemove(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                  color: Colors.black, shape: BoxShape.circle),
              child: const Icon(Icons.clear, size: 20, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
