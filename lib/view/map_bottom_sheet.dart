import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/view/map_route_planner_sheet.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import '../helper/font_helper.dart';

enum SplitDirection { vertical, horizontal, diagonal }

class LocationDetailsSheet extends StatelessWidget {
   final LatLng position;
   Function(LatLng position) onViewCadastralParcelClick;
   Function(LatLng position,String profile) onGetRouteMapClick;
   Function(List<Polygon> splitPolygons, int numberOfSplits)? onParcelSplit;
   VoidCallback? onCloseBottomSheet;
   VoidCallback? onRemoveSplit;
   final CadastralData? cadastralData;
   final Polygon? selectedPolygon;
   final bool hasSplitPolygons;
   bool? isRoute;
   String? distance;
   String? duration;

   LocationDetailsSheet({super.key, required this.position,required this.onViewCadastralParcelClick,required this.onGetRouteMapClick, this.onParcelSplit, this.onCloseBottomSheet, this.onRemoveSplit, this.cadastralData, this.selectedPolygon, this.hasSplitPolygons = false, this.isRoute,this.duration,this.distance});

  // Colors for split polygons - alternating colors for better visibility
  static const List<Color> _splitColors = [
    Color(0x8066BB6A), // Green with alpha
    Color(0x8042A5F5), // Blue with alpha
    Color(0x80FFA726), // Orange with alpha
    Color(0x80AB47BC), // Purple with alpha
    Color(0x80EF5350), // Red with alpha
    Color(0x8026C6DA), // Cyan with alpha
    Color(0x80FFEE58), // Yellow with alpha
    Color(0x808D6E63), // Brown with alpha
    Color(0x80EC407A), // Pink with alpha
    Color(0x807E57C2), // Deep purple with alpha
  ];

  /// Generates sub-polygons by splitting the parent polygon
  List<Polygon> generateSplitPolygons(Polygon polygon, int numberOfSplits, {SplitDirection direction = SplitDirection.vertical}) {
    if (numberOfSplits < 2 || polygon.points.isEmpty) return [];

    List<Polygon> splitPolygons = [];
    List<LatLng> points = polygon.points;

    // Calculate bounding box
    double minLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    double maxLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    double minLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    double maxLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    double width = maxLng - minLng;
    double height = maxLat - minLat;

    if (direction == SplitDirection.horizontal) {
      double latStep = height / numberOfSplits;
      for (int i = 0; i < numberOfSplits; i++) {
        double startLat = minLat + (latStep * i);
        double endLat = minLat + (latStep * (i + 1));

        List<LatLng> subPolygonPoints = _createHorizontalSubPolygon(points, startLat, endLat, minLng, maxLng);

        if (subPolygonPoints.length >= 3) {
          splitPolygons.add(Polygon(
            points: subPolygonPoints,
            color: Color(0xff87eaa2),

            // color: _splitColors[i % _splitColors.length],
            borderColor: Colors.black,
            borderStrokeWidth: 1.0,
            label: "${polygon.label ?? ''}-${i + 1}",
          ));
        }
      }
    } else if (direction == SplitDirection.vertical) {
      double lngStep = width / numberOfSplits;
      for (int i = 0; i < numberOfSplits; i++) {
        double startLng = minLng + (lngStep * i);
        double endLng = minLng + (lngStep * (i + 1));

        List<LatLng> subPolygonPoints = _createVerticalSubPolygon(points, startLng, endLng, minLat, maxLat);

        if (subPolygonPoints.length >= 3) {
          splitPolygons.add(Polygon(
            points: subPolygonPoints,
            color: Color(0xff87eaa2),
            // color: _splitColors[i % _splitColors.length],
            borderColor: Colors.black,
            borderStrokeWidth: 1.0,
            label: "${polygon.label ?? ''}-${i + 1}",
          ));
        }
      }
    } else if (direction == SplitDirection.diagonal) {
      // Diagonal splitting from bottom-left to top-right
      for (int i = 0; i < numberOfSplits; i++) {
        double startRatio = i / numberOfSplits;
        double endRatio = (i + 1) / numberOfSplits;

        List<LatLng> subPolygonPoints = _createDiagonalSubPolygon(
          points, startRatio, endRatio, minLat, maxLat, minLng, maxLng,
        );

        if (subPolygonPoints.length >= 3) {
          splitPolygons.add(Polygon(
            points: subPolygonPoints,
            color: Color(0xff87eaa2),

            // color: _splitColors[i % _splitColors.length],
            borderColor: Colors.black,
            borderStrokeWidth: 1.0,
            label: "${polygon.label ?? ''}-${i + 1}",
          ));
        }
      }
    }

    return splitPolygons;
  }

  /// Create a sub-polygon for horizontal split
  List<LatLng> _createHorizontalSubPolygon(List<LatLng> polygonPoints, double startLat, double endLat, double minLng, double maxLng) {
    List<LatLng> subPolygon = [];

    // Get bottom edge intersections
    List<LatLng> bottomIntersections = _findHorizontalIntersections(polygonPoints, startLat, minLng, maxLng);
    // Get top edge intersections
    List<LatLng> topIntersections = _findHorizontalIntersections(polygonPoints, endLat, minLng, maxLng);

    // Add points that fall within this horizontal band from original polygon
    List<LatLng> pointsInBand = polygonPoints.where((p) => p.latitude >= startLat && p.latitude <= endLat).toList();

    // Build the sub-polygon
    if (bottomIntersections.isNotEmpty) {
      subPolygon.addAll(bottomIntersections);
    }

    // Add right side points (sorted by latitude ascending)
    List<LatLng> rightPoints = pointsInBand.where((p) =>
      p.longitude > (minLng + maxLng) / 2
    ).toList();
    rightPoints.sort((a, b) => a.latitude.compareTo(b.latitude));
    subPolygon.addAll(rightPoints);

    if (topIntersections.isNotEmpty) {
      // Add top intersections in reverse order
      subPolygon.addAll(topIntersections.reversed);
    }

    // Add left side points (sorted by latitude descending)
    List<LatLng> leftPoints = pointsInBand.where((p) =>
      p.longitude <= (minLng + maxLng) / 2
    ).toList();
    leftPoints.sort((a, b) => b.latitude.compareTo(a.latitude));
    subPolygon.addAll(leftPoints);

    return _removeDuplicates(subPolygon);
  }

  /// Create a sub-polygon for vertical split
  List<LatLng> _createVerticalSubPolygon(List<LatLng> polygonPoints, double startLng, double endLng, double minLat, double maxLat) {
    List<LatLng> subPolygon = [];

    // Get left edge intersections
    List<LatLng> leftIntersections = _findVerticalIntersections(polygonPoints, startLng, minLat, maxLat);
    // Get right edge intersections
    List<LatLng> rightIntersections = _findVerticalIntersections(polygonPoints, endLng, minLat, maxLat);

    // Add points that fall within this vertical band from original polygon
    List<LatLng> pointsInBand = polygonPoints.where((p) => p.longitude >= startLng && p.longitude <= endLng).toList();

    // Build the sub-polygon
    if (leftIntersections.isNotEmpty) {
      subPolygon.addAll(leftIntersections);
    }

    // Add top side points (sorted by longitude ascending)
    List<LatLng> topPoints = pointsInBand.where((p) =>
      p.latitude > (minLat + maxLat) / 2
    ).toList();
    topPoints.sort((a, b) => a.longitude.compareTo(b.longitude));
    subPolygon.addAll(topPoints);

    if (rightIntersections.isNotEmpty) {
      // Add right intersections in reverse order
      subPolygon.addAll(rightIntersections.reversed);
    }

    // Add bottom side points (sorted by longitude descending)
    List<LatLng> bottomPoints = pointsInBand.where((p) =>
      p.latitude <= (minLat + maxLat) / 2
    ).toList();
    bottomPoints.sort((a, b) => b.longitude.compareTo(a.longitude));
    subPolygon.addAll(bottomPoints);

    return _removeDuplicates(subPolygon);
  }

  List<LatLng> _removeDuplicates(List<LatLng> points) {
    if (points.isEmpty) return points;
    List<LatLng> result = [points.first];
    for (int i = 1; i < points.length; i++) {
      if ((points[i].latitude - result.last.latitude).abs() > 0.000001 ||
          (points[i].longitude - result.last.longitude).abs() > 0.000001) {
        result.add(points[i]);
      }
    }
    return result;
  }

  /// Find intersection points of a horizontal line with polygon edges
  List<LatLng> _findHorizontalIntersections(List<LatLng> polygonPoints, double lat, double minLng, double maxLng) {
    List<LatLng> intersections = [];

    for (int i = 0; i < polygonPoints.length; i++) {
      LatLng p1 = polygonPoints[i];
      LatLng p2 = polygonPoints[(i + 1) % polygonPoints.length];

      if ((p1.latitude <= lat && p2.latitude >= lat) || (p1.latitude >= lat && p2.latitude <= lat)) {
        if (p1.latitude != p2.latitude) {
          double t = (lat - p1.latitude) / (p2.latitude - p1.latitude);
          double intersectLng = p1.longitude + t * (p2.longitude - p1.longitude);

          if (intersectLng >= minLng && intersectLng <= maxLng) {
            intersections.add(LatLng(lat, intersectLng));
          }
        }
      }
    }

    intersections.sort((a, b) => a.longitude.compareTo(b.longitude));
    return intersections;
  }

  List<LatLng> _findVerticalIntersections(List<LatLng> polygonPoints, double lng, double minLat, double maxLat) {
    List<LatLng> intersections = [];

    for (int i = 0; i < polygonPoints.length; i++) {
      LatLng p1 = polygonPoints[i];
      LatLng p2 = polygonPoints[(i + 1) % polygonPoints.length];

      if ((p1.longitude <= lng && p2.longitude >= lng) || (p1.longitude >= lng && p2.longitude <= lng)) {
        if (p1.longitude != p2.longitude) {
          double t = (lng - p1.longitude) / (p2.longitude - p1.longitude);
          double intersectLat = p1.latitude + t * (p2.latitude - p1.latitude);

          if (intersectLat >= minLat && intersectLat <= maxLat) {
            intersections.add(LatLng(intersectLat, lng));
          }
        }
      }
    }

    intersections.sort((a, b) => a.latitude.compareTo(b.latitude));
    return intersections;
  }


  List<LatLng> _createDiagonalSubPolygon(
    List<LatLng> polygonPoints,
    double startOffset,
    double endOffset,
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  ) {
    List<LatLng> subPolygon = [];

    double width = maxLng - minLng;
    double height = maxLat - minLat;
    double diagonal = width + height;

    // Find intersections with start diagonal line
    List<LatLng> startIntersections = _findDiagonalLineIntersections(
      polygonPoints, startOffset, minLat, maxLat, minLng, maxLng,
    );

    // Find intersections with end diagonal line
    List<LatLng> endIntersections = _findDiagonalLineIntersections(
      polygonPoints, endOffset, minLat, maxLat, minLng, maxLng,
    );

    // Get original polygon points that fall within this diagonal band
    List<LatLng> pointsInBand = [];
    for (var p in polygonPoints) {
      double pointDiagValue = (p.longitude - minLng) + (p.latitude - minLat);
      double pointOffset = pointDiagValue / diagonal;
      if (pointOffset >= startOffset - 0.0001 && pointOffset <= endOffset + 0.0001) {
        pointsInBand.add(p);
      }
    }

    // Build sub-polygon by collecting points in order
    List<LatLng> allPoints = [];

    // Add start line intersections
    allPoints.addAll(startIntersections);

    // Add polygon points that are in the band, following polygon order
    int n = polygonPoints.length;
    for (int i = 0; i < n; i++) {
      LatLng p = polygonPoints[i];
      if (pointsInBand.contains(p)) {
        allPoints.add(p);
      }
    }

    // Add end line intersections in reverse
    allPoints.addAll(endIntersections.reversed);

    // Sort points to form a proper polygon (convex hull approach)
    if (allPoints.length >= 3) {
      subPolygon = _sortPointsClockwise(allPoints);
    }

    return _removeDuplicates(subPolygon);
  }

  /// Sort points in clockwise order around their centroid
  List<LatLng> _sortPointsClockwise(List<LatLng> points) {
    if (points.length < 3) return points;

    // Calculate centroid
    double centLat = points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
    double centLng = points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length;

    // Sort by angle from centroid
    List<LatLng> sorted = List.from(points);
    sorted.sort((a, b) {
      double angleA = _atan2(a.latitude - centLat, a.longitude - centLng);
      double angleB = _atan2(b.latitude - centLat, b.longitude - centLng);
      return angleA.compareTo(angleB);
    });

    return sorted;
  }

  double _atan2(double y, double x) {
    return (y.isNaN || x.isNaN) ? 0 : (x == 0 && y == 0) ? 0 :
           (x >= 0 ? (y >= 0 ? y / (x + y.abs() + 0.0001) : -y / (x + y.abs() + 0.0001) + 4) :
           (y >= 0 ? 2 - y / (-x + y.abs() + 0.0001) : 2 + y / (-x + y.abs() + 0.0001)));
  }

  /// Find intersection points of a diagonal line with polygon edges
  /// The diagonal line is defined by: (lng - minLng) + (lat - minLat) = offset * diagonal
  List<LatLng> _findDiagonalLineIntersections(
    List<LatLng> polygonPoints,
    double offset,
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  ) {
    List<LatLng> intersections = [];

    double width = maxLng - minLng;
    double height = maxLat - minLat;
    double diagonal = width + height;
    double targetSum = offset * diagonal;

    // The diagonal line equation: (lng - minLng) + (lat - minLat) = targetSum
    // This means: lat + lng = targetSum + minLat + minLng = constant

    double lineConstant = targetSum + minLat + minLng;

    // Find intersections with each polygon edge
    for (int i = 0; i < polygonPoints.length; i++) {
      LatLng p1 = polygonPoints[i];
      LatLng p2 = polygonPoints[(i + 1) % polygonPoints.length];

      // Edge line: p1 to p2
      // Parametric form: P = p1 + t * (p2 - p1), where t in [0, 1]
      // lat = p1.lat + t * (p2.lat - p1.lat)
      // lng = p1.lng + t * (p2.lng - p1.lng)
      //
      // Diagonal line: lat + lng = lineConstant
      // Substituting: p1.lat + t*(p2.lat-p1.lat) + p1.lng + t*(p2.lng-p1.lng) = lineConstant
      // (p1.lat + p1.lng) + t * ((p2.lat - p1.lat) + (p2.lng - p1.lng)) = lineConstant
      // t = (lineConstant - p1.lat - p1.lng) / ((p2.lat - p1.lat) + (p2.lng - p1.lng))

      double denom = (p2.latitude - p1.latitude) + (p2.longitude - p1.longitude);

      if (denom.abs() < 1e-10) {
        // Edge is parallel to diagonal line
        continue;
      }

      double t = (lineConstant - p1.latitude - p1.longitude) / denom;

      if (t >= 0 && t <= 1) {
        double intersectLat = p1.latitude + t * (p2.latitude - p1.latitude);
        double intersectLng = p1.longitude + t * (p2.longitude - p1.longitude);
        intersections.add(LatLng(intersectLat, intersectLng));
      }
    }

    // Sort intersections along the diagonal line direction
    intersections.sort((a, b) => a.longitude.compareTo(b.longitude));
    return intersections;
  }

  Widget _buildDirectionOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? ColorHelper.darkGreen : Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? ColorHelper.darkGreen : Colors.grey[400]!,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.black,
              size: 24,
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isVisited=((cadastralData?.enterpriseIdentificationCount ?? 0) > 0 || (cadastralData?.enterpriseCount ?? 0) > 0 || (cadastralData?.isAbsenceOfEconomicActivity?.toLowerCase()=="yes"));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18,vertical: 5),
      child:

      cadastralData!=null?
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 5,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          isRoute==true?
         Column(
           children: [
             RouteSummaryCard(duration: duration??"", distance: distance??"",profile: getCtx()!.read<SurveyCubit>().state.routesResponses?.metadata?.query.profile,

               onChangeRoute:(profile)=> onGetRouteMapClick(position,profile),
             ),
             Divider()
           ],
         ) :Container(),


          Text('Parcelle cadastrale', style: DeviceType.isMobile(context)?FontHelper.bodyStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.captionStyle(color:Colors.black,fontWeight: FontWeight.bold)),

          Text(cadastralData?.cadastralParcel??"",style: DeviceType.isMobile(context)?FontHelper.captionStyle(color: Colors.black):FontHelper.smallStyle(color:Colors.black)),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            children: [
              Container(
                  padding: EdgeInsets.symmetric(
                      horizontal:10,
                      vertical: 10),
                  decoration: BoxDecoration(
                    color: ColorHelper.biege, // Replace with your soft pink/biege
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(isVisited?tr("visited"):tr("toVisit"),style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold))),
            (  cadastralData?.isAbsenceOfEconomicActivity=="Yes" || cadastralData?.isAbsenceOfEconomicActivity=="Oui")?
            Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10),
                decoration: BoxDecoration(
                  color: ColorHelper.cyan, // White background for the second tag
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("Absence d’activité économique",style:DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold))):
            Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10),
                  decoration: BoxDecoration(
                    color: ColorHelper.cyan, // White background for the second tag
                    borderRadius: BorderRadius.circular(8),
                  ),
              child: Text(
                '${(cadastralData?.enterpriseCount ?? 0) + (cadastralData?.enterpriseIdentificationCount ?? 0)} Enterprise(s)',
                style: DeviceType.isMobile(context)
                    ? FontHelper.smallStyle(color: Colors.black, fontWeight: FontWeight.bold)
                    : FontHelper.extraSmallStyle(fontWeight: FontWeight.bold),
              ))],
          ),
          Divider(),

          Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                padding:  EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.biege,ColorHelper.biege]),
                        borderColor: ColorHelper.text ,
                        onPressed:()=> onViewCadastralParcelClick(position),
                        child: Text("Voir la parcelle cadastrale",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())),
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.darkGreen,ColorHelper.darkGreen]),
                        onPressed:()=> onGetRouteMapClick(position,"driving-car"),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.turn_slight_right,color: Colors.white,),
                            Text("S'y rendre",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.white):FontHelper.extraSmallStyle(color: Colors.white)),
                          ],
                        )
                    ),
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.biege,ColorHelper.biege]),
                        borderColor: ColorHelper.text ,
                        onPressed:() async {
                          double selectedValue = 2;
                          SplitDirection selectedDirection = SplitDirection.vertical;

                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                            ),
                            builder: (modalContext) {
                              return StatefulBuilder(
                                builder: (modalContext, setModalState) {
                                  return Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [

                                        Text(
                                          "Diviser la parcelle cadastrale en : ${selectedValue.toStringAsFixed(0)}",
                                          style: FontHelper.bodyStyle(
                                              color: Colors.black, fontWeight: FontWeight.bold),
                                        ),
                                        Slider(
                                          activeColor:  Colors.orange,
                                          value: selectedValue,
                                          min: 2,
                                          max: 10,
                                          divisions: 8,
                                          label: selectedValue.toStringAsFixed(0),
                                          onChanged: (v) => setModalState(() => selectedValue = v),
                                        ),

                                        SizedBox(height: 16),

                                        Text(
                                          "Direction de division",
                                          style: FontHelper.bodyStyle(
                                              color: Colors.black, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(height: 10),

                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            _buildDirectionOption(
                                              label: "Vertical",
                                              icon: Icons.swap_horiz,
                                              isSelected: selectedDirection == SplitDirection.vertical,
                                              onTap: () => setModalState(() => selectedDirection = SplitDirection.vertical),
                                            ),
                                            _buildDirectionOption(
                                              label: "Horizontal",
                                              icon: Icons.swap_vert,
                                              isSelected: selectedDirection == SplitDirection.horizontal,
                                              onTap: () => setModalState(() => selectedDirection = SplitDirection.horizontal),
                                            ),
                                            _buildDirectionOption(
                                              label: "Diagonal",
                                              icon: Icons.turn_slight_right,
                                              isSelected: selectedDirection == SplitDirection.diagonal,
                                              onTap: () => setModalState(() => selectedDirection = SplitDirection.diagonal),
                                            ),
                                          ],
                                        ),

                                        SizedBox(height: 20),

                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: ColorHelper.darkGreen,
                                               minimumSize: Size(double.infinity, 45)),
                                          onPressed: () async {
                                            if (cadastralData != null && selectedValue >= 2) {
                                              // Call the split parcel function
                                              await context.read<SurveyCubit>().splitCadastralParcel(
                                                parentParcel: cadastralData!,
                                                numberOfSplits: selectedValue.toInt(),
                                              );

                                              // Generate split polygons if polygon is available
                                              if (selectedPolygon != null && onParcelSplit != null) {
                                                List<Polygon> splitPolygons = generateSplitPolygons(
                                                  selectedPolygon!,
                                                  selectedValue.toInt(),
                                                  direction: selectedDirection,
                                                );

                                                // Save split polygons to local storage
                                                await context.read<SurveyCubit>().saveSplitPolygons(
                                                  cadastralData!.name ?? "",
                                                  splitPolygons,
                                                );

                                                onParcelSplit!(splitPolygons, selectedValue.toInt());
                                              }
                                            }
                                            // Close the modal first
                                            Navigator.pop(modalContext);
                                            // Close the main bottom sheet (map_bottom_sheet)
                                            if (onCloseBottomSheet != null) {
                                              onCloseBottomSheet!();
                                            }
                                          },
                                          child: Text("Soumettre", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        ),

                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        child: Text("Diviser",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())),
                    // Remove split button - only visible when there are split polygons for this parcel
                    if (hasSplitPolygons)
                      MyButton(
                          height: DeviceType.isMobile(context)?40:49,
                          gradient: LinearGradient(colors: [Colors.red.shade100, Colors.red.shade100]),
                          borderColor: Colors.red,
                          onPressed: () async {
                            // Show confirmation dialog
                            bool? confirm = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: Text("Supprimer la division", style: FontHelper.bodyStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                                content: Text("Êtes-vous sûr de vouloir supprimer la division de cette parcelle?", style: FontHelper.smallStyle(color: Colors.black)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogContext, false),
                                    child: Text("Annuler", style: TextStyle(color: Colors.grey)),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogContext, true),
                                    child: Text("Supprimer", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              // Delete split polygons from storage
                              await context.read<SurveyCubit>().deleteSplitParcels(cadastralData?.name ?? "");

                              // Notify parent to remove from UI
                              if (onRemoveSplit != null) {
                                onRemoveSplit!();
                              }

                              // Close the bottom sheet
                              if (onCloseBottomSheet != null) {
                                onCloseBottomSheet!();
                              }
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.delete_outline, color: Colors.red, size: 18),
                              SizedBox(width: 4),
                              Text("Supprimer division", style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.red):FontHelper.extraSmallStyle(color: Colors.red)),
                            ],
                          )),
                  ],
                ),
              ),
              Divider(),

              Text(cadastralData?.name??"",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "Section : ",
                                  style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.section,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "LOTS : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.lots,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "ILOTS : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.ilots,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ] 
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "SAID : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.said,
                                  style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ]
                        )
                    )
                  ]
              ),
              Divider(),
              Text.rich(
                  TextSpan(
                      children:[
                        TextSpan(
                            text: "${tr("creation")} : ",
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.creation??"")),
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                        ),
                      ]
                  )
              ),
              Text.rich(
                  TextSpan(
                      children:[
                        TextSpan(
                            text: "${tr("modified")} : ",
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.modified ??"")),
                            style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                        ),
                      ]
                  )
              ),

              Divider(),

              Row(
                children: [
                  Icon(Icons.location_pin,color: ColorHelper.darkGreen,),
                  Text(tr("addressCadastral"),style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              Text(cadastralData?.cadastralParcelAddress??"",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("latitude : ${double.parse(cadastralData?.latitude??"").toStringAsFixed(4)}",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
                  Text("longitude : ${double.parse(cadastralData?.longitude??"").toStringAsFixed(4)}",style: DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())
                ],
              ),

              Divider(),

            ],
          ),
        ],
      ):SizedBox.shrink(),
    );
  }
}
