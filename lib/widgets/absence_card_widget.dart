import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:flutter/material.dart';

import '../helper/color_helper.dart';
import '../helper/responsive_helper.dart';

class AbsenceCardWidget extends StatelessWidget {
  final List<String> imageUrls;
  final String comment;
  final String creationDate;
  final String modificationDate;
  final int videoCount;

  const AbsenceCardWidget({
    super.key,
    required this.imageUrls,
    required this.comment,
    required this.creationDate,
    required this.modificationDate,
    this.videoCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context, 2)),
      decoration: BoxDecoration(
        border:Border.all(color: ColorHelper.containerBorder),
            borderRadius: BorderRadius.circular(10)
      ),
      child: Padding(
        padding:  EdgeInsets.all(Responsive.padding(context, 3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              "Absence d’activité économique",
              style: FontHelper.bodyStyle(color: Colors.black,fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Count
            Text(
              "${imageUrls.length} photo(s) et $videoCount vidéo(s)",
              style: TextStyle(fontSize: 14, color: Colors.grey[800]),
            ),
            const SizedBox(height: 12),

            // Images Row
            SizedBox(
              height: 70,
              child: Row(
                children: List.generate(imageUrls.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrls[index],
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                })
                  ..add( // Add video thumbnail with play button
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Image.network(
                          //   imageUrls.first, // placeholder for video thumb
                          //   width: 70,
                          //   height: 70,
                          //   fit: BoxFit.cover,
                          // ),
                          // CircleAvatar(
                          //   radius: 14,
                          //   backgroundColor: Colors.orange,
                          //   child: Icon(Icons.play_arrow, size: 16, color: Colors.white),
                          // ),
                        ],
                      ),
                    ),
                  ),
              ),
            ),
            const SizedBox(height: 12),

            // Comment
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
                      Text(
                        "Commentaire",
                        style: FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.w400)
                      ),
                      Text(
                        comment,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),

            // Dates
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDateLabel("Date de création :", formatDateTime(DateTime.parse(creationDate))),
                _buildDateLabel("Date de modification :", formatDateTime(DateTime.parse(modificationDate))),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDateLabel(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: FontHelper.captionStyle(color: Colors.black,fontWeight: FontWeight.w400)),
        Text(value,
        style: FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.w400)),

    ],
    );
  }
}
