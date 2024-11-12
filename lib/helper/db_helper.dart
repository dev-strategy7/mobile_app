
import 'package:hive_flutter/hive_flutter.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/survey_entry_model.dart';
import 'package:survey_app/model/user_model.dart';

import '../model/template_model.dart';


class DbHelper {
  static const String _template = "template";
  static const String _surveyList="surveyList";
  static const String _userData="userData";
  static const String _saveSurveyData="saveSurveyData";
  static const String _status="_status";
  static const String _fileKey="fileKey";
  static const String _dataKey="dataKey";


  // Set Template data to the local database
  setTemplateDataToLocal( data) async {
    var box = Hive.box("surveyAppData");
    await box.put(_template,data);
    // print('Template saved with ID: ${data.id}, Returned ID: ');
  }

  // Retrieve Template data from local database
  getTemplateDataLocal() {
    var box = Hive.box("surveyAppData");
    final templates = box.get(_template);

    print("Total templates in the box: $templates");

    return templates ?? Template();
  }

  setSurveyList(data)async{
    var box=Hive.box("surveyList");
    await box.put(_surveyList,data);
  }

  getSurveyList(){
    var box=Hive.box("surveyList");
    final surveyList=box.get(_surveyList);
    return surveyList ?? CadestralSurveyData();
  }

  setUserData(data)async{
    var box=Hive.box("userData");
    await box.put(_userData,data);
  }

  getUserData(){
    var box=Hive.box("userData");
    final userData=box.get(_userData);
    return userData ?? UserData();
  }

  Future<void> saveSurveyData(List<Map<String, dynamic>> data, String status, String cadName) async {
    var box = await Hive.openBox("saveSurveyData");

    // Check if the box already contains saved survey data
    List<SurveyEntryModel> existingData = await box.get(_saveSurveyData, defaultValue:  <SurveyEntryModel>[]);

    // Convert the incoming data and status to SurveyEntry objects
      // Create a SurveyEntry object with the data and status
      var surveyEntry = SurveyEntryModel(data: data, status: status, cadName: cadName);
      // Add the new SurveyEntry to the existing data list
      existingData.add(surveyEntry);

    // Save the updated list of SurveyEntry objects
    await box.put(_saveSurveyData, existingData);
  }


  getSurveyData() async {
    var box= Hive.box("saveSurveyData");
    final surveyData=await box.get(_saveSurveyData);
    return surveyData??<SurveyEntryModel>[];
  }


  getSurveyStatus(){
    var box=Hive.box("saveSurveyData");
    final status=box.get(_status);
    return status??"";
  }

  deleteSurveyData(index) async {
    var box=Hive.box("saveSurveyData");
    await box.deleteAt(index);
  }


// Check how many templates are stored in the box

}

