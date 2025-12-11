import 'dart:convert';
import 'dart:ui';

import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/user_model.dart';

import '../model/template_model.dart';

class DbHelper {
  static const String _template = "template";
  static const String _surveyList = "surveyList";
  static const String _userData = "userData";
  static const String _saveSurveyData = "saveSurveyData";
  static const String _listOfCad = "listOfCad";
  static const String _listOfIdCad = "listOfIdCad";
  static const String _absentOfActivity="AbsentOfActivity";

  // Set Template data to the local database
  setTemplateDataToLocal(data) async {
    var box = Hive.box("surveyAppData");
    await box.put(_template, data);
    // print('Template saved with ID: ${data.id}, Returned ID: ');
  }

  // Retrieve Template data from local database
  getTemplateDataLocal() {
    var box = Hive.box("surveyAppData");
    final templates = box.get(_template);

    return templates ?? Template();
  }

  setSurveyList(data) async {
    var box = Hive.box("surveyList");
    await box.put(_surveyList, data);
  }

  getSurveyList() {
    var box = Hive.box("surveyList");
    final surveyList = box.get(_surveyList);
    return surveyList ?? CadestralSurveyData();
  }

  setUserData(data) async {
    var box = Hive.box("userData");
    await box.put(_userData, data);
  }

  getUserData() {
    var box = Hive.box("userData");
    final userData = box.get(_userData);
    return userData ?? UserData();
  }

  // Future<void> saveSurveyData(
  //     List<Map<dynamic, dynamic>> data, String? status, String cadName) async {
  //   var box = await Hive.box("saveSurveyData");
  //
  //   // Check if the box already contains saved survey data
  //   List<SurveyEntryModel> existingData =
  //       await box.get(_saveSurveyData, defaultValue: <SurveyEntryModel>[]);
  //
  //   // Convert the incoming data and status to SurveyEntry objects
  //   // Create a SurveyEntry object with the data and status
  //   var surveyEntry =
  //       SurveyEntryModel(data: data, status: status, cadName: cadName);
  //   // Add the new SurveyEntry to the existing data list
  //   existingData.add(surveyEntry);
  //
  //   // Save the updated list of SurveyEntry objects
  //   await box.put(_saveSurveyData, existingData);
  // }

  Future<void> saveEnterprise(
      String cadName, Map<dynamic, dynamic> data) async {
    try {
      var box = Hive.box("saveSurveyData");

      // Retrieve the existing data or initialize an empty map if not present
      Map<dynamic, dynamic> existingData =
          await box.get(_listOfCad, defaultValue: <dynamic, dynamic>{});

      // Access or initialize the list for the provided cadName
      List<dynamic> enterprises = existingData.putIfAbsent(cadName, () => []);

      // Check if `data` is already present in the list to avoid duplicates
      bool exists = enterprises.any((e) =>
          e['detail']['name_or_business_name']?.toLowerCase() ==
          data['detail']["name_or_business_name"]?.toLowerCase());

      // Add `data` only if it does not already exist
      if (!exists) {
        enterprises.add(data);
      }

      // Save the updated data back to Hive
      await box.put(_listOfCad, existingData);
      print("${data['detail']['email']} is saved in db");
    } catch (e) {
      print("Error saving enterprise data: $e");
      rethrow;
      // Log error to handle potential issues
    }
  }

  Future<void> saveIdentityEnterprise(
      String cadName, Map<dynamic, dynamic> data) async {
    try {
      var box = Hive.box("saveIdentitySurveyData");

      // Retrieve the existing data or initialize an empty map if not present
      Map<dynamic, dynamic> existingData =
          await box.get(_listOfIdCad, defaultValue: <dynamic, dynamic>{});

      // Access or initialize the list for the provided cadName
      List<dynamic> enterprises = existingData.putIfAbsent(cadName, () => []);

      // Check if `data` is already present in the list to avoid duplicates
      bool exists = enterprises.any((e) =>
          e['detail']['name_or_trade_name']?.toLowerCase() ==
          data['detail']["name_or_trade_name"]?.toLowerCase());

      // Add `data` only if it does not already exist
      if (!exists) {
        enterprises.add(data);
      }

      // Save the updated data back to Hive
      await box.put(_listOfIdCad, existingData);
    } catch (e) {
      print("Error saving identity enterprise data: $e");
      rethrow;
      // Log error to handle potential issues
    }
  }

  Future<void> updateEnterprise(String key, Map<dynamic, dynamic> data) async {
    var box = Hive.box("saveSurveyData");

    // Retrieve the existing data or initialize an empty map
    Map<dynamic, dynamic> existingData =
        await box.get(_listOfCad, defaultValue: <dynamic, dynamic>{});

    // Access or initialize the list
    List<dynamic> enterprises = existingData.putIfAbsent(key, () => []);

    // Extract name to search
    var targetName =
        data['detail']?['name_or_business_name']?.toString().toLowerCase();

    // Find index if exists
    int existingIndex = enterprises.indexWhere((e) =>
        e['detail']?['name_or_business_name']?.toString().toLowerCase() ==
        targetName);

    if (existingIndex != -1) {
      // Update existing
      enterprises[existingIndex] = data;
      print("${data['detail']['email']} updated at index $existingIndex");
    } else {
      // Add new
      enterprises.add(data);
      print("${data['detail']['email']} added to db");
    }

    // Save back
    await box.put(_listOfCad, existingData);
  }

  updateIdentityEnterprise(String key, Map<dynamic, dynamic> data) async {
    var box = Hive.box("saveIdentitySurveyData");

    // Retrieve the existing data or initialize an empty map if not present
    Map<dynamic, dynamic> existingData =
        await box.get(_listOfIdCad, defaultValue: <dynamic, dynamic>{});

    // Access or initialize the list for the provided key
    List<dynamic> enterprises = existingData.putIfAbsent(key, () => []);
    // Extract name to search
    var targetName =
        data['detail']?['name_or_trade_name']?.toString().toLowerCase();

    // Find index if exists
    int existingIndex = enterprises.indexWhere((e) =>
        e['detail']?['name_or_trade_name']?.toString().toLowerCase() ==
        targetName);

    if (existingIndex != -1) {
      // Update the enterprise data at the specified index
      enterprises[existingIndex] = data;
    } else {
      // Add new data if the index is exactly at the end of the list
      enterprises.add(data);
    }
    // Save the updated data back to Hive
    await box.put(_listOfIdCad, existingData);
  }

  getEnterprise(String cadName) async {
    try {
      var box = Hive.box("saveSurveyData");

      // Retrieve the data with a default value if it doesn't exist
      var data = await box.get(_listOfCad, defaultValue: <dynamic, dynamic>{});

      // Return the list for `cadName` if it exists, otherwise an empty list
      return data[cadName] ?? [];
    } catch (e) {
      // Log error and return an empty list if something goes wrong
      print("Error retrieving enterprise data: $e");
      return [];
    }
  }

  getIdentityEnterprise({String? cadName}) async {
    var box = Hive.box("saveIdentitySurveyData");
    var data = await box.get(_listOfIdCad, defaultValue: <dynamic, dynamic>{});
    return (cadName != null ? data[cadName] : data) ?? [];
  }

  deleteIdentityEnterprise(String cadName, String? name) async {
    var box = Hive.box("saveIdentitySurveyData");
    Map<dynamic, dynamic> data =
        await box.get(_listOfIdCad, defaultValue: <dynamic, dynamic>{});

    if (data.containsKey(cadName)) {
      var cadList = data[cadName];

      if (cadList is List && cadList.isNotEmpty) {
        cadList.removeWhere(
            (e) => e is Map && e['detail']['name_or_trade_name'] == name);

        // If cadList is empty, remove the cadName key from data
        if (cadList.isEmpty) {
          data.remove(cadName);
        }
        await box.put(_listOfIdCad, data); // Save the updated data back to Hive
      }
    }
  }

  getEnterpriseList() async {
    var box = Hive.box("saveSurveyData");
    var data = await box.get(_listOfCad, defaultValue: <dynamic, dynamic>{});
    return data;
  }

  // getSurveyData() async {
  //   var box = Hive.box("saveSurveyData");
  //   final surveyData = await box.get(_saveSurveyData);
  //   return surveyData ?? <SurveyEntryModel>[];
  // }

  // deleteSurveyData(index) async {
  //   var box = Hive.box("saveSurveyData");
  //   await box.deleteAt(index);
  // }
  deleteEnterprise(String cadName) async {
    var box = Hive.box("saveSurveyData");
    Map<dynamic, dynamic> data =
        await box.get(_listOfCad, defaultValue: <dynamic, dynamic>{});
    if (data.containsKey(cadName)) {
      data.remove(cadName);
    }
  }

  getMapPolygons(key) async {
    var box = Hive.box("mapCadastral");
    var data = await box.get(key, defaultValue: []);
    if (data.length > 0) {
      List<dynamic> polygonsData = jsonDecode(data);
      return polygonsData.map<Polygon>((data) {
        return Polygon(
          points: (data['points'] as List).map<LatLng>((point) {
            return LatLng(point['lat'], point['lng']);
          }).toList(),
          label: data['label'],
          color: Color(data['color']),
          borderColor: Color(data['borderColor']),
          borderStrokeWidth: data['borderStrokeWidth'],
        );
      }).toList();
    } else {
      return <Polygon<Object>>[];
    }
  }

  setMapPolygons(key, polygons) async {
    var box = Hive.box("mapCadastral");
    String polygonsJson = jsonEncode(polygons.map((polygon) {
      return {
        'points': polygon.points
            .map((p) => {'lat': p.latitude, 'lng': p.longitude})
            .toList(),
        'label': polygon.label,
        'color': polygon.color.value,
        'borderColor': polygon.borderColor.value,
        'borderStrokeWidth': polygon.borderStrokeWidth,
      };
    }).toList());
    await box.put(key, polygonsJson);
    print('Polygons saved as JSON.');
  }

  storeUnsavedEnterprises(
      String unsaved, cadName, Map<dynamic, dynamic> data) async {
    var box = Hive.box("unsavedSurvey");

// Retrieve the existing data or initialize an empty map if not present
    Map<dynamic, dynamic> existingData =
        await box.get(unsaved, defaultValue: <dynamic, dynamic>{});

// Ensure `cadName` exists as a list in the map
    if (!existingData.containsKey(cadName)) {
      existingData[cadName] = []; // Initialize if not present
    }

    List<dynamic> enterprises = existingData[cadName];
    int existingIndex;
    if (unsaved == "unsaved") {
      existingIndex = enterprises.indexWhere((e) =>
          e['detail']['name_or_business_name']?.toLowerCase() ==
          data['detail']["name_or_business_name"]?.toLowerCase());
    } else {
      existingIndex = enterprises.indexWhere((e) =>
          e['detail']['name_or_trade_name']?.toLowerCase() ==
          data['detail']["name_or_trade_name"]?.toLowerCase());
    }
// Find the index of the existing entry (if any)

    if (existingIndex != -1) {
      // If found, update the existing entry
      enterprises[existingIndex] = data;
    } else {
      // If not found, add the new entry
      enterprises.add(data);
    }

// Save the updated data back to Hive
    existingData[cadName] = enterprises; // Ensure the modified list is stored
    await box.put(unsaved, existingData);
  }

  getUnsavedEnterprises(unsaved, cadName) async {
    var box = Hive.box("unsavedSurvey");
    var data = await box.get(unsaved, defaultValue: <dynamic, dynamic>{});

    // Return the list for `cadName` if it exists, otherwise an empty list
    return data[cadName] ?? [];
  }

  getAllUnsavedEnterprises()async{
    var box=Hive.box("unsavedSurvey");
    var data=await box.get("unsaved",defaultValue: <dynamic,dynamic>{});
    return data??[];
  }

  Future<void> deleteUnsavedEnterprise(
      unsaved, String cadName, String name) async {
    var box = Hive.box("unsavedSurvey");
    Map<dynamic, dynamic> data =
        await box.get(unsaved, defaultValue: <dynamic, dynamic>{});

    if (data.containsKey(cadName)) {
      List<dynamic> enterprises = data[cadName];

      // Remove enterprise only if 'detail' does not contain 'unsaved'

      if (unsaved == "unsaved") {
        enterprises.removeWhere((e) =>
            e is Map &&
            e.containsKey('detail') &&
            e['detail'].containsKey('name_or_business_name') &&
            e['detail']['name_or_business_name'].toLowerCase() ==
                name.toLowerCase());
      } else {
        enterprises.removeWhere((e) =>
            e is Map &&
            e.containsKey('detail') &&
            e['detail'].containsKey('name_or_trade_name') &&
            e['detail']['name_or_trade_name'].toLowerCase() ==
                name.toLowerCase());
      }

      // If the list becomes empty after deletion, remove the cadName entry
      if (enterprises.isEmpty) {
        data.remove(cadName);
      } else {
        data[cadName] = enterprises; // Update modified list
      }

      // Save updated data back to Hive
      await box.put(unsaved, data);
    }
  }


  Future<void> saveAbsentOfEconomicActivity({
    required String cadName,
    required dynamic economicActivityBody,
  }) async {
    var box = Hive.box("economicActivity");

    // Check for duplicate key
    if (cadName.isNotEmpty && !box.containsKey(cadName) ) {
      await box.put(cadName, economicActivityBody);
    } else {
      // You can log, throw, or ignore based on your app logic
      print("Key '$cadName' already exists. Skipping insertion.");
    }
  }
  
    getAllAbsentOfEconomicActivity(){
    var box = Hive.box("economicActivity");
    List allValues =  box.values.toList();
    print(allValues);
    return allValues;

    }
  deleteAbsentOfEconomicActivity(key) async {
    var box = Hive.box("economicActivity");
     await box.delete(key);

  }
  getSingleAbsentOfEconomicActivity(key){
    var box = Hive.box("economicActivity");
      var data=box.get(key);
      print("$key:$data");
      return data;


  }

  // Split Parcel Methods
  Future<void> saveSplitParcels(String parentParcelName, List<CadastralData> splitParcels) async {
    var box = Hive.box("splitParcels");

    // Convert CadastralData list to JSON-serializable format
    List<Map<String, dynamic>> parcelsJson = splitParcels.map((parcel) => parcel.toJson()).toList();

    await box.put(parentParcelName, parcelsJson);
    print("Split parcels saved for parent: $parentParcelName");
  }

  Future<List<CadastralData>> getSplitParcels(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    var data = await box.get(parentParcelName, defaultValue: <dynamic>[]);

    if (data is List && data.isNotEmpty) {
      return data.map<CadastralData>((json) => CadastralData.fromJson(Map<String, dynamic>.from(json))).toList();
    }
    return [];
  }

  Future<Map<String, List<CadastralData>>> getAllSplitParcels() async {
    var box = Hive.box("splitParcels");
    Map<String, List<CadastralData>> allSplitParcels = {};

    for (var key in box.keys) {
      var data = box.get(key);
      if (data is List && data.isNotEmpty) {
        allSplitParcels[key.toString()] = data
            .map<CadastralData>((json) => CadastralData.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
    }
    return allSplitParcels;
  }

  Future<void> deleteSplitParcels(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    await box.delete(parentParcelName);
    print("Split parcels deleted for parent: $parentParcelName");
  }

  /// Save split lines (polylines) for a parcel
  Future<void> saveSplitLines(String parentParcelName, List<List<Map<String, double>>> linesData) async {
    var box = Hive.box("splitParcels");

    // Get existing data or create new
    Map<String, dynamic> existingData = Map<String, dynamic>.from(
      box.get("${parentParcelName}_lines", defaultValue: {}) ?? {}
    );

    existingData['lines'] = linesData;
    existingData['timestamp'] = DateTime.now().toIso8601String();

    await box.put("${parentParcelName}_lines", existingData);
    print("Split lines saved for parent: $parentParcelName");
  }

  /// Get split lines for a parcel
  Future<List<List<Map<String, double>>>> getSplitLines(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    var data = box.get("${parentParcelName}_lines", defaultValue: {});

    if (data is Map && data.containsKey('lines')) {
      List<dynamic> lines = data['lines'];
      return lines.map<List<Map<String, double>>>((line) {
        return (line as List).map<Map<String, double>>((point) {
          return Map<String, double>.from(point);
        }).toList();
      }).toList();
    }
    return [];
  }

  /// Delete split lines for a parcel
  Future<void> deleteSplitLines(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    await box.delete("${parentParcelName}_lines");
    print("Split lines deleted for parent: $parentParcelName");
  }

  /// Save split polygons for a parcel
  Future<void> saveSplitPolygons(String parentParcelName, List<Map<String, dynamic>> polygonsData) async {
    var box = Hive.box("splitParcels");

    Map<String, dynamic> data = {
      'polygons': polygonsData,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await box.put("${parentParcelName}_polygons", data);
    print("Split polygons saved for parent: $parentParcelName");
  }

  /// Get split polygons for a parcel
  Future<List<Map<String, dynamic>>> getSplitPolygons(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    var data = box.get("${parentParcelName}_polygons", defaultValue: {});

    if (data is Map && data.containsKey('polygons')) {
      List<dynamic> polygons = data['polygons'];
      return polygons.map<Map<String, dynamic>>((polygon) {
        return Map<String, dynamic>.from(polygon);
      }).toList();
    }
    return [];
  }

  /// Delete split polygons for a parcel
  Future<void> deleteSplitPolygons(String parentParcelName) async {
    var box = Hive.box("splitParcels");
    await box.delete("${parentParcelName}_polygons");
    print("Split polygons deleted for parent: $parentParcelName");
  }

  /// Get all split polygon parcel names
  Future<List<String>> getAllSplitPolygonParcelNames() async {
    var box = Hive.box("splitParcels");
    List<String> parcelNames = [];

    for (var key in box.keys) {
      if (key.toString().endsWith('_polygons')) {
        parcelNames.add(key.toString().replaceAll('_polygons', ''));
      }
    }
    return parcelNames;
  }

}
