import 'package:hive_flutter/hive_flutter.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/enterprise_data_model.dart';
import 'package:survey_app/model/survey_entry_model.dart';
import 'package:survey_app/model/user_model.dart';

import '../model/template_model.dart';

class DbHelper {
  static const String _template = "template";
  static const String _surveyList = "surveyList";
  static const String _userData = "userData";
  static const String _saveSurveyData = "saveSurveyData";
  static const String _listOfCad = "listOfCad";
  static const String _status = "_status";
  static const String _fileKey = "fileKey";
  static const String _dataKey = "dataKey";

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

    print("Total templates in the box: $templates");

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

  Future<void> saveSurveyData(
      List<Map<String, dynamic>> data, String? status, String cadName) async {
    var box = await Hive.box("saveSurveyData");

    // Check if the box already contains saved survey data
    List<SurveyEntryModel> existingData =
        await box.get(_saveSurveyData, defaultValue: <SurveyEntryModel>[]);

    // Convert the incoming data and status to SurveyEntry objects
    // Create a SurveyEntry object with the data and status
    var surveyEntry =
        SurveyEntryModel(data: data, status: status, cadName: cadName);
    // Add the new SurveyEntry to the existing data list
    existingData.add(surveyEntry);

    // Save the updated list of SurveyEntry objects
    await box.put(_saveSurveyData, existingData);
  }

  // saveEnterprise(String cadName, EnterPrise data) async {
  //   var box = Hive.box("saveSurveyData");
  //   Map<String, List<EnterPrise>> existingData =
  //       await box.get(_listOfCad, defaultValue: <String, List<EnterPrise>>{});
  //   if (existingData.containsKey(cadName)) {
  //     existingData[cadName]?.forEach((e) {
  //       if (e.nameOrBusinessName?.toLowerCase() !=
  //           data.nameOrBusinessName?.toLowerCase()) {
  //         existingData[cadName]!.add(data);
  //       }
  //     });
  //   } else {
  //     existingData[cadName] = [data];
  //   }
  //   await box.put(_listOfCad, existingData);
  // }

  saveEnterprise(String cadName, EnterPrise data) async {
    var box = Hive.box("saveSurveyData");
    Map<String, List<EnterPrise>> existingData =
    (await box.get(_listOfCad, defaultValue: <String, List<EnterPrise>>{}));
    if (existingData.containsKey(cadName)) {
      // Check if `data` is already present in the list to avoid duplicates
      bool exists = existingData[cadName]!.any((e) =>
      e.nameOrBusinessName?.toLowerCase() ==
          data.nameOrBusinessName?.toLowerCase());
      if (!exists) {
        existingData[cadName]!.add(data);
      }
    } else {
      // If cadName doesn't exist, add a new list with the data
      List<EnterPrise> newData=[];
      newData.add(data);
      existingData[cadName] = newData;
    }

    await box.put(_listOfCad, existingData);
  }

  Future<void> updateEnterprise(String key, int index, EnterPrise data) async {
    var box = Hive.box("saveSurveyData");
    Map<String, List<EnterPrise>> existingData =
        await box.get(_listOfCad, defaultValue: <String, List<EnterPrise>>{});

    // Check if the key exists and the index is within range
    if (existingData.containsKey(key)) {
      List<EnterPrise>? enterprises = existingData[key];

      if (enterprises != null && index >= 0 && index < enterprises.length) {
        // Update the EnterPrise data at the specific index
        enterprises[index] = data;
      } else {
        // If index is out of range, you could handle it here (e.g., log an error or add data)
        print("Index out of range");
      }
    } else {
      // If the key does not exist, create a new list with the provided data
      existingData[key] = [data];
    }

    // Save the updated data back to Hive
    await box.put(_listOfCad, existingData);
  }

  getEnterprise(String cadName) async {
    var box = Hive.box("saveSurveyData");
    var data = await box.get(_listOfCad);
    if (data!=null && data?.containsKey(cadName)) {
      return data[cadName];
    }
    return <EnterPrise>[];
  }

  getEnterpriseList() async {
    var box = Hive.box("saveSurveyData");
    var data =
        await box.get(_listOfCad, defaultValue: <String, List<EnterPrise>>{});

    return data;
  }

  getSurveyData() async {
    var box = Hive.box("saveSurveyData");
    final surveyData = await box.get(_saveSurveyData);
    return surveyData ?? <SurveyEntryModel>[];
  }

  getSurveyStatus() {
    var box = Hive.box("saveSurveyData");
    final status = box.get(_status);
    return status ?? "";
  }

  deleteSurveyData(index) async {
    var box = Hive.box("saveSurveyData");
    await box.deleteAt(index);
  }

// Check how many templates are stored in the box
}
