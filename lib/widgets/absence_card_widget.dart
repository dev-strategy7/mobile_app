
import 'dart:collection';
import 'dart:convert';

import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/widgets/thumbnail_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/font_helper.dart';
import '../helper/responsive_helper.dart';
import '../model/absent_of_activity_model.dart';

class AbsenceCardWidget extends StatelessWidget {
  final List? imageUrls; // Contains both images and videos
  final String comment;
  final String creationDate;
  final String modificationDate;
  final bool? isBase64;

  const AbsenceCardWidget({
    super.key,
    required this.imageUrls,
    required this.comment,
    required this.creationDate,
    required this.modificationDate,
    this.isBase64
  });

  bool _isVideoUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith(".mp4") || lower.endsWith(".mov") || lower.endsWith(".avi") || lower.endsWith(".mkv");
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Responsive.padding(context, 3);
    final borderRadius = BorderRadius.circular(8);

    // Collect all URLs
    List<dynamic> urls = [];
     urls = (imageUrls ?? []).map((e) {
      if (e is FileAttachment) {
        return e.fileData;
      } else if (e is String) {
        return e;
      } else if (e is Map && e.containsKey('fileData')) {
        return e['fileData'];
      } else {
        return '';
      }
    }).toList();


    return Container(
      padding: EdgeInsets.all(Responsive.padding(context, 2)),
      decoration: BoxDecoration(
        border: Border.all(color: ColorHelper.containerBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Absence d’activité économique",
              style: FontHelper.bodyStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Text(
              "${urls.where((e) => !_isVideoUrl(isBase64 == true ? "" : e)).length} photo(s) et ${urls.where((e) => _isVideoUrl(isBase64 == true ? "" : e)).length} vidéo(s)",
              style: TextStyle(fontSize: 14, color: Colors.grey[800]),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: urls.length,
                separatorBuilder: (_, __) => SizedBox(width: spacing),
                itemBuilder: (context, index) {
                  final rawUrl = urls[index];
                  final isVideo = _isVideoUrl(isBase64 == true ? "" : rawUrl);
                  final fullUrl = isBase64 == true ? "" : "https://portail.groupstrategy7.com$rawUrl";

                  return ClipRRect(
                    borderRadius: borderRadius,
                    child: SizedBox(
                      width: 70,
                      height: 70,
                      child: GestureDetector(
                        onTap: () {
                          openScreen(
                            fullScreenSlider,
                            args: LinkedHashMap.from({
                              "images": urls,
                              "index": index,
                              "isBase64": isBase64 ?? false,
                            }),
                          );
                        },
                        child: isBase64 == true
                            ? (isVideo
                            ? const Icon(Icons.videocam, size: 30)
                            : Image.memory(
                          decodeBase64Image(rawUrl),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image, size: 30),
                        ))
                            : (isVideo
                            ? VideoThumbnailWidget(
                          videoUrl: fullUrl,
                          radius: borderRadius,
                        )
                            : Image.network(
                          fullUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image, size: 30),
                        )),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Container(
                  width: 4,
                  height: 50,
                  color: Colors.brown[200],
                  margin: const EdgeInsets.only(right: 8),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Commentaire", style: FontHelper.smallStyle(color: Colors.black, fontWeight: FontWeight.w400)),
                      Text(comment, maxLines: 3, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateLabel("Date de création :", formatDateTime(DateTime.parse(creationDate))),
                _buildDateLabel("Date de modification :", formatDateTime(DateTime.parse(modificationDate))),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildDateLabel(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: FontHelper.captionStyle(color: Colors.black, fontWeight: FontWeight.w400)),
        Text(value, style: FontHelper.smallStyle(color: Colors.black, fontWeight: FontWeight.w400)),
      ],
    );
  }
  Uint8List decodeBase64Image(String base64String) {
    try {
      return base64Decode(base64String.split(',').last); // in case it contains "data:image/...;base64,"
    } catch (e) {
      return Uint8List(0); // fallback on error
    }
  }

}
