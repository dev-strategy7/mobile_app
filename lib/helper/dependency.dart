import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/marker_model.dart';
import 'package:REPAE/service/markers_manager.dart';
import 'package:archive/archive_io.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../bloc/survey_cubit.dart';
import '../model/enterprise_map_model.dart';
import '../model/polygon_tile.dart';
import 'nav_observer.dart';

class TileCoordinate {
  final int x;
  final int y;

  TileCoordinate(this.x, this.y);
}

String replaceWithFrenchApostrophe(String input) {
  return input.replaceAll("'", "’");
}
Future<Uint8List?> getVideoThumbnail(String videoUrl) async {
  try {
    final thumbnail = await VideoThumbnail.thumbnailData(
      video: videoUrl,
      imageFormat: ImageFormat.JPEG,
      maxHeight: 100, // choose a size you need
      quality: 75,
    );
    return thumbnail;
  } catch (e) {
    debugPrint("Thumbnail error: $e");
    return null;
  }
}

List<TileCoordinate> getCoveringTiles(LatLngBounds bounds, int zoom) {
  final topLeft = latLngToTile(bounds.north, bounds.west, zoom);
  final bottomRight = latLngToTile(bounds.south, bounds.east, zoom);

  final tiles = <TileCoordinate>[];
  for (int x = topLeft.x; x <= bottomRight.x; x++) {
    for (int y = topLeft.y; y <= bottomRight.y; y++) {
      tiles.add(TileCoordinate(x, y));
    }
  }
  return tiles;
}

TileCoordinate latLngToTile(double lat, double lon, int zoom) {
  final latRad = lat * pi / 180.0;
  final n = pow(2.0, zoom);

  final x = ((lon + 180.0) / 360.0 * n).floor();
  final y =
      ((1.0 - log(tan(latRad) + 1.0 / cos(latRad)) / pi) / 2.0 * n).floor();

  return TileCoordinate(x, y);
}

/// get current Context
BuildContext? getCtx([BuildContext? context]) =>
    NavObserver.navKey.currentContext ?? context;

TextTheme getTextTheme(context) => Theme.of(context).textTheme;

void hideKeyboard(BuildContext buildContext) {
  FocusScopeNode currentFocus = FocusScope.of(buildContext);
  if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}

Future<void> loadPolygonZipToHive(Box tileBox,
    {void Function(int, int)? onProgress}) async {
  final byteData = await rootBundle.load('assets/polygons.zip');
  final archive = ZipDecoder().decodeBytes(byteData.buffer.asUint8List());

  final jsonFiles = archive
      .where((file) => file.isFile && file.name.endsWith('.json'))
      .toList();
  int totalFiles = jsonFiles.length;
  int processedFiles = 0;

  int successCount = 0;
  int failureCount = 0;

  for (final file in jsonFiles) {
    try {
      final content = utf8.decode(file.content);
      final jsonData = jsonDecode(content);

      final parts = file.name.split('/');
      if (parts.length >= 5) {
        final region = parts[1];
        final z = parts[2];
        final x = parts[3];
        final y = parts[4].split('.').first;

        final key = '$region-$z-$x-$y';
        final tile = PolygonTile(
          int.parse(z),
          int.parse(x),
          int.parse(y),
          (jsonData['polygons'] as List).map<LabeledPolygon>((polygon) {
            final points = (polygon['points'] as List).map<LatLngPoint>((pt) {
              return LatLngPoint(
                (pt['lat'] as num).toDouble(),
                (pt['lng'] as num).toDouble(),
              );
            }).toList();

            final label = polygon['label'] as String;
            final color = '0x4DB388FF';

            return LabeledPolygon(
              points: points,
              label: label,
              color: color,
            );
          }).toList(),
          (jsonData['metadata']['bounds'] as List)
              .map((b) => (b as num).toDouble())
              .toList(),
        );

        await tileBox.put(key, tile);
        successCount++;
      } else {
        failureCount++;
      }
    } catch (e) {
      failureCount++;
    }

    processedFiles++;
    if (onProgress != null) {
      onProgress(processedFiles, totalFiles);
    }
  }

  print("Successfully inserted: $successCount");
  print("Failed/skipped: $failureCount");
  print('✅ Loaded $totalFiles polygons from zip into Hive');
}

Future<void> initializeTileDatabase(
    {void Function(int, int)? onProgress}) async {
  try {
    print('Opening Hive box for polygon tiles...');
    final tileBox = await Hive.openBox('polygon_tiles');

    print('Hive box opened. Current count: ${tileBox.length}');
    if (tileBox.length > 10000) {
      print('Existing count: ${tileBox.length}');
      return;
    }

    await loadPolygonZipToHive(tileBox, onProgress: onProgress);

    print('Tile database initialization complete');
  } catch (e) {
    print('Error initializing tile database: $e');
  }
}

class Tile {
  final int x;
  final int y;
  Tile(this.x, this.y);
}
//

extension MessageToMarker on Message {
  MapMarkerModel? toMarkerModel() {
    if (cadastralParentDetails != null && cadastralParentDetails!.isNotEmpty) {
      final detail = cadastralParentDetails!.first;

      if (detail.latitude != null &&
          detail.longitude != null &&
          double.tryParse(detail.latitude!) != null &&
          double.tryParse(detail.longitude!) != null) {
        return MapMarkerModel(
          name: name ?? 'Unnamed',
          latitude: double.parse(detail.latitude!),
          longitude: double.parse(detail.longitude!),
          status: status ?? 'unknown',
          cadastralParent: cadastralParent,
        );
      }
    }
    return null;
  }
}

bool isEmailValid(String email) {
  String pattern =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
  RegExp regex = RegExp(pattern);
  return regex.hasMatch(email);
}

enum FieldType {
  textField,
  dropdown,
  phone,
  check,
  int,
  date,
  attach,
  location,
  currency,
  link,
  table,
  radio
}

FieldType getFieldType(String type) {
  if (type == "data" || type == "smalltext") {
    return FieldType.textField;
  } else if (type == "phone") {
    return FieldType.phone;
  } else if (type == "select" || type == "autocomplete") {
    return FieldType.dropdown;
  } else if (type == 'radio') {
    return FieldType.radio;
  } else if (type == "check" || type == "Select") {
    return FieldType.check;
  } else if (type == "date") {
    return FieldType.date;
  } else if (type == "datetime") {
    return FieldType.date;
  } else if (type == "attach") {
    return FieldType.attach;
  } else if (type == "currency") {
    return FieldType.currency;
  } else if (type == "int") {
    return FieldType.int;
  } else if (type == "link") {
    return FieldType.link;
  } else if (type == "table") {
    return FieldType.table;
  }

  return FieldType.textField;
}

TextInputType getInputType(String type) {
  if (type == "data" || type == "smalltext") {
    return TextInputType.text;
  } else if (type == "phone") {
    return TextInputType.phone;
  } else if (type == "currency") {
    TextInputType.number;
  }
  return TextInputType.text;
}

// Custom TextInputFormatter to handle currency formatting
class CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat currencyFormatter;
  final double maxValue; // Maximum allowed value

  CurrencyInputFormatter(this.currencyFormatter,
      {this.maxValue = 1000000000000});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String newText = newValue.text.replaceAll(',', '').replaceAll('\$', '');
    if (newText.isNotEmpty) {
      double value = double.tryParse(newText) ?? 0.0;
      // Enforce the maximum limit
      if (value > maxValue) {
        return oldValue; // Reject the new value if it exceeds the limit
      }
      String formatted = currencyFormatter.format(value);

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    return newValue;
  }
}

formatAddress(SurveyState provider) {
  List<String> addressParts = [];

  void addIfNotEmpty(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      addressParts.add(value.trim());
    }
  }

  // Add address components in a structured manner
  addIfNotEmpty(provider.getCurrentAddress?.name?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.street?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.subLocality?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.locality?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.subAdministrativeArea?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.administrativeArea?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.postalCode?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.country?.toString());

  return addressParts.join(", ");
}

enum SurveyStatus {
  pendingVerification,
  pendingSupervisorValidation,
  supervisorRejected,
  saidCheifRejected,
  pendingSaidChiefApproval,
  submitted,
  issue
}

SurveyStatus getSurveyStatus(String status) {
  switch (status) {
    case "Pending Verification":
      return SurveyStatus.pendingVerification;

    case "Pending Supervisor Validation":
      return SurveyStatus.pendingSupervisorValidation;

    case "Supervisor Rejected":
      return SurveyStatus.supervisorRejected;

    case "SAID Cheif Rejected":
      return SurveyStatus.saidCheifRejected;

    case "Pending SAID Chief Approval":
      return SurveyStatus.pendingSaidChiefApproval;

    case "Submitted":
      return SurveyStatus.submitted;

    default:
      return SurveyStatus
          .pendingVerification; // Optional: handle unknown statuses
  }
}

getStatusTextColor(SurveyStatus status) {
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return Colors.redAccent[100];
    case SurveyStatus.saidCheifRejected:
      return Color(0xffBA1A1A);
    case SurveyStatus.supervisorRejected:
      return Color(0xffBA1A1A);
    case SurveyStatus.pendingSupervisorValidation:
      return Color(0xffE17200);
    case SurveyStatus.pendingVerification:
      return Colors.black45;
    case SurveyStatus.submitted:
      return Color(0xff13512D);
    case SurveyStatus.issue:
      return ColorHelper.white;
  }
}

getSurveyStatusColor(SurveyStatus status) {
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return ColorHelper.pendingSaidChiefApproval;
    case SurveyStatus.saidCheifRejected:
      return ColorHelper.rejectedStatus;
    case SurveyStatus.supervisorRejected:
      return ColorHelper.rejectedStatus;
    case SurveyStatus.pendingSupervisorValidation:
      return ColorHelper.pendingSupervisorValidation;
    case SurveyStatus.pendingVerification:
      return ColorHelper.pendingVerification;
    case SurveyStatus.submitted:
      return ColorHelper.successStatus;

    case SurveyStatus.issue:
      return ColorHelper.white;
  }
}

String? getPermission(
    String name, List role, SurveyStatus status, String? enterpriseName) {
  if (name == "Administrator") {
    return "write"; // Admin has full write access
  }
  // if(role.any((r)=>r.role=='Observer')){
  //   return 'read';
  // }

  // if (status != SurveyStatus.pendingVerification &&
  //     status != SurveyStatus.submitted &&
  //     role.any((r) =>
  //         r.role == "Investigator" ||
  //         r.role == "Investigator Assessment Agent")) {
  //   return null;
  // }
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return role.any((r) => r.role == "Saidchief" || r.role == "SurveyAdmin")
          ? "write"
          : "read";

    case SurveyStatus.saidCheifRejected:
      return role.any((r) => r.role == "Supervisor") ? "write" : "read";

    case SurveyStatus.supervisorRejected:
      return role.any((r) => r.role == "Investigator Assessment Agent")
          ? "write"
          : "read";

    case SurveyStatus.pendingSupervisorValidation:
      return role.any((r) => r.role == "Supervisor") ? "write" : "read";

    case SurveyStatus.pendingVerification:
      return (role.any((r) =>
                  r.role == "Investigator" ||
                  r.role == "Investigator Assessment Agent") &&
              enterpriseName == null)
          ? "write"
          : "read";

    case SurveyStatus.submitted:
      return role.any((r) => r.role == "SurveyAdmin") ? "write" : "read";

    case SurveyStatus.issue:
      return null;

    default:
      return "read"; // Default to read if no condition matches
  }
}
// Calculate the exact height you want in pixels
double getBottomSheetHeight(BuildContext context) {
  // Define your desired heights in pixels
  const double mobileHeight = 142.0; // Adjust this value
  const double tabletHeight = 194.0;  // Adjust this value

  return DeviceType.isMobile(context) ? mobileHeight : tabletHeight;
}

// Convert pixel height to fraction of screen height
double getBottomSheetFraction(BuildContext context) {
  final screenHeight = MediaQuery.of(context).size.height;
  final desiredHeight = getBottomSheetHeight(context);
  return desiredHeight / screenHeight;
}
/// Function to format a DateTime object into a string representing just the date.
String formatDate(DateTime dateTime) {
  return DateFormat('dd-MM-yyyy').format(dateTime); // Adjust format as needed
}

/// Function to format a DateTime object into a string representing just the time with AM/PM.
String formatTime(DateTime dateTime) {
  return DateFormat('hh:mm a').format(dateTime); // 12-hour format with AM/PM
}

/// Function to format a DateTime object into a string representing both date and time with AM/PM.
String formatDateTime(DateTime dateTime) {
  return '${formatDate(dateTime)} ${formatTime(dateTime)}'; // Combine date and time formats
}

String cleanErrorMessage(String errorMessage, {isPhone = false}) {
  // Remove the "rappe.exceptions.InvalidPhoneNumberError:" part
  String cleanedMessage = '';
  if (isPhone) {
    cleanedMessage = errorMessage.replaceAll(
        RegExp(r"rappe\.exceptions\.InvalidPhoneNumberError:\s*"), "");
  } else {
     cleanedMessage = errorMessage
        .replaceAll(RegExp(r"^.*?:\s*"), "")     // remove the leading part before colon
        .replaceAll("_", " ");                   // replace underscores with spaces
  }

  // Remove any HTML tags (anything inside <>)
  cleanedMessage = cleanedMessage.replaceAll(RegExp(r"<.*?>"), "");

  return cleanedMessage;
}

Map<dynamic, dynamic> removeSpecificKeys(
    Map<dynamic, dynamic> inputMap, List<String> keysToRemove) {
  for (var key in keysToRemove) {
    inputMap.remove(key);
  }
  return inputMap;
}
