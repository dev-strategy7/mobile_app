import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/model/absent_of_activity_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:REPAE/model/enterprise_map_model.dart';
import 'package:REPAE/model/identification_template_model.dart';
import 'package:REPAE/model/route_response_model.dart';
import 'package:REPAE/model/user_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/api_helper.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/map_helper.dart';
import 'package:REPAE/model/cadastral_cad_plot_model.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/geo_spatial_data.dart';
import 'package:REPAE/model/get_all_form_data.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/service/connectivity_service.dart';
import 'package:http/http.dart' as http;
import 'package:r_tree/r_tree.dart';

class SurveyCubit extends Cubit<SurveyState> {
  SurveyCubit() : super(SurveyState(spatialTree: RTree<CadastralData>(), sectionLayerPolygons: [],currentFilter: []));
  List<EnterPriseLegalFormData>? dataRes;
  int? dropDownCount;
  List<EnterPriseLegalFormData>? mainActivityRes;


  // Initialize DbHelper with Store

  addEnterPrise() {
    try {
      state.list?.insert(
          0,
          EnterPriseData(
            companyName: "${tr("enterprise")} ${(state.list?.length ?? 0) + 1}",
            formPostData: {"doctype": "Enterprise", "detail": {}},
            identifyFormPostData: {
              "doctype": "Enterprise Identification",
              "detail": {}
            },
          ));
      emit(state.copyWith(list: state.list));
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }


  ({String? companyName, Map<String, Object> formPostData, Map? identifyFormPostData})convertFromEnterpriseToIdentification(EnterPriseData? identifyFormPostData){
    return (
        companyName:identifyFormPostData?.companyName,
        formPostData: {"doctype": "Enterprise", "detail": {}},
        identifyFormPostData: identifyFormPostData?.identifyFormPostData
  );

  }

  convertFromIdentificationToEnterprise(item){
   return EnterPriseData.fromJson(
       {
      "companyName": item?.companyName,
      "formPostData": {"doctype": "Enterprise", "detail": {}},
      "identifyFormPostData": item?.identifyFormPostData
    });
  }
  Future<List<Map<String, dynamic>>> convertFilesToBase64(List files) async {
    const String baseUrl = 'https://portail.groupstrategy7.com';

    return await Future.wait(files.map((file) async {
      final fileMap = Map<String, dynamic>.from(file ?? {});
      final fileUrl = fileMap['file_url'];

      // Construct complete URL
      final completeUrl = (fileUrl is String && !fileUrl.startsWith('http'))
          ? '$baseUrl$fileUrl'
          : fileUrl;

      String? base64String;
      try {
        if (completeUrl != null) {
          final response = await http.get(Uri.parse(completeUrl));
          if (response.statusCode == 200) {
            base64String = base64Encode(response.bodyBytes);
          }
        }
      } catch (e) {
        print('Failed to convert file to base64: $e');
      }

      return {
        if (fileMap.containsKey('file_name')) 'file_name': fileMap['file_name'],
        if (base64String != null) 'file_data': base64String,
      };
    }));
  }

   Future<EnterPriseData> convertIdFormToControlForm(item) async {
    final detail = Map<String, dynamic>.from(item?.identifyFormPostData['detail'] ?? {});

    // Rename the key: from 'name_or_trade_name' to 'name_or_business_name'
    if (detail.containsKey('name_or_trade_name')) {
      detail['name_or_business_name'] = detail.remove('name_or_trade_name');
    }
    if (detail.containsKey('name')) {
      detail['identification_name'] = detail.remove('name');
    }

    // Keep only allowed keys
    const allowedKeys = ['name_or_business_name', 'company_address', 'latitude','longitude','cadastral_parent','files','identification_name'];
    final filteredDetail = {
      for (var key in allowedKeys)
        if (detail.containsKey(key)) key: detail[key],
    };

    if (filteredDetail.containsKey('files') && filteredDetail['files'] is List) {
      filteredDetail['files'] = await convertFilesToBase64(filteredDetail['files']);

    }


    return EnterPriseData.fromJson(
        {
            "companyName": item?.companyName,
            "formPostData": {
              "doctype": "Enterprise",
              "detail": filteredDetail,
              "files":filteredDetail.remove('files')
            },
            "identifyFormPostData": {"doctype": "Enterprise Identification", "detail": {}},
         });
  }

  disableScreen(processState) {
    emit(state.copyWith(getTemplateProcessState: processState));
  }

  connectionChanged(internet) {
    emit(state.copyWith(connectionStatus: internet));
  }

  updateFilter({filter,sort}) {
    var filterData;
    if(filter!=null){
      filterData=state.currentFilter;
      filterData?.add(filter);
    }
    emit(state.copyWith(currentFilter: filterData??state.currentFilter,selectedSortOption: sort));
  }

  void updateSurveyType(SurveyType? type) {
    emit(state.copyWith(selectedSurveyType: type));
  }

  updateSurveyStatus(String? status){
    emit(state.copyWith(selectedSurveyStatus:status ));
  }


  showSelectedRegionFilter() {
    String selectedRegion = state.currentFilter?.firstWhere(
            (filter) => filter.contains('region'),
            orElse: () => null)?[2] ??
        "";
    return selectedRegion != ""
        ? selectedRegion
        : '';
  }

  showSelectedMunicipalityFilter() {
    String selectedMunicipality = state.currentFilter?.firstWhere(
            (filter) => filter.contains('municipality'),
            orElse: () => null)?[2] ??
        "";
    return selectedMunicipality != ""
        ? selectedMunicipality
        : '';
  }

  void addSaidList(List<String> saidList) {
    state.saidList?.clear();
    emit(
      state.copyWith(
        saidList: List.from(saidList),
      ),
    );
  }


  showSelectedDateFilter() {
    String selectedDateRange = state.currentFilter
            ?.firstWhere((filter) => filter.contains('created_datetime'),
                orElse: () => null)?[2]
            ?.join(" ${tr("to")} ") ??
        "";
    return selectedDateRange != ""
        ? selectedDateRange
        : "";
  }

  showSelectedSectionFilter() {
    List<String> selectedSection = state.currentFilter?.firstWhere(
            (filter) => filter.contains('section'),
            orElse: () => null)?[2] ??
        [];
    return selectedSection;
  }

  showSelectedParcelNumberFilter() {
    List? selectedParcelNumber = state.currentFilter?.firstWhere(
            (filter) => filter.contains('cadastral_parcel_number'),
            orElse: () => null)?[2] ??
        [];
    return selectedParcelNumber;
  }

  addInEnterpriseName(index, bool isModified) {
    // Extract keys to safely iterate without modifying the map during iteration
    var keys = state.list?[index].formPostData?['detail']?.keys.toList();

    if (keys != null) {
      for (var key in keys) {
        if (key.contains("name_or_business_name")) {
          state.list![index].companyName = state
              .list![index].formPostData?['detail']["name_or_business_name"];
        }
        if (isModified) {
          state.list![index].formPostData?['detail']["isModified"] = isModified;
        }
      }
    }
    emit(state.copyWith(list: state.list));
  }

  addInIdentityEnterpriseName(index) {
    // Extract keys to safely iterate without modifying the map during iteration
    var keys =
        state.list![index].identifyFormPostData?['detail']?.keys.toList();

    if (keys != null) {
      for (var key in keys) {
        if (key.contains("name_or_trade_name")) {
          var item=state.list![index];
        if(item is EnterPriseData){
        item.companyName = item
              .identifyFormPostData?['detail']["name_or_trade_name"];
        }
        else{
         item?.companyName = item.identifyFormPostData?['detail']["name_or_trade_name"];
          print(item.companyName);
        }

        }
      }
    }
    emit(state.copyWith(list: state.list));
  }

  getCurrentLocation() async {
    List<ConnectivityResult> connectivityStatus =
        await ConnectivityService().getConnectivityStatus();
    if (!connectivityStatus.contains(ConnectivityResult.none)) {
      try {
        var currentPosition = await MapHelper().getCurrentLocation();
        state.currentLocation = currentPosition;
        state.getCurrentAddress = (await MapHelper().getAddressFromLatLng(
            state.currentLocation?.latitude ?? 0,
            state.currentLocation?.longitude ?? 0));

        emit(state.copyWith(
            currentLocation: state.currentLocation,
            getCurrentAddress: state.getCurrentAddress));
        print(state.getCurrentAddress);
      } catch (error) {
        print(error.toString());
      }
    }
  }

  getGeoPolygons() async {
    state.geoPolygons = await DbHelper().getMapPolygons("_totalPolygons");
    emit(state.copyWith(geoPolygons: state.geoPolygons));
  }

  // Method to update the data of a specific ent object
  void initializeTableData(int index, String parentName, List<Fields> field) {
    // Initialize `formPostData[parentName]` as an empty list
    state.list![index].formPostData?['detail'][parentName] ??= [];

    Map<String, String> row = {};
    for (var f in field) {
      row[f.fieldName ?? ""] = ""; // Add fields dynamically from the list
    }

    // Add the constructed row to the list
    if (state.list![index].formPostData?['detail'][parentName] == []) {
      state.list![index].formPostData?['detail'][parentName]!.add(row);
    }
  }

  void addTableData(int index, String parentName, List<Fields> field) {
    // Initialize `formPostData[parentName]` as an empty list

    Map<String, String> row = {};
    for (var f in field) {
      row[f.fieldName ?? ""] = ""; // Add fields dynamically from the list
    }

    if (state.list![index].formPostData?['detail']![parentName] == null) {
      state.list![index].formPostData?['detail'][parentName] = [row];
    } else {
      (state.list![index].formPostData?['detail'][parentName] as List).add(row);
    }

    // Emit the updated state
    emit(state.copyWith(list: state.list));
  }

  updateSurveyData(int index, String key, dynamic value,
      {bool? isUpdateUI = false,
      bool isFileModified = false,
      bool isFile = false}) {
    // Initialize new activities or establishments list
    List<Map<String, String>> newActivities;

    // Check if the key is for secondary activities
    if (key == "number_of_secondary_activities") {
      int activityCount = int.tryParse(value) ?? 0; // Safely parse the integer
      newActivities = List.generate(
          activityCount,
          (index) => {
                "name_of_secondary_activities": "",
                "details_of_secondary_activities": "",
                "is_data_added": "Yes"
              });

      // Update the corresponding field in formPostData
      state.list![index].formPostData?['detail']![key] = value;
      state.list![index].formPostData?['detail']
          ["enterprise_secondary_activities"] = newActivities;
      isUpdateUI = true;
      // Check if the key is for establishments
    } else if (key == "number_of_establishments") {
      int establishmentCount =
          int.tryParse(value) ?? 0; // Safely parse the integer
      newActivities = List.generate(
          establishmentCount,
          (index) => {
                "name_of_establishment": "",
                "location_of_establishment": "",
                "is_data_added": "Yes"
              });

      // Update the corresponding field in formPostData
      state.list![index].formPostData?['detail'][key] = value;
      state.list![index].formPostData?['detail']["establishments"] =
          newActivities;
    } else {
      if (key == "name_or_business_name") {
        value = replaceWithFrenchApostrophe(value);
      }

      state.list![index].formPostData?['detail'][key] = value;
    }

    // Emit the updated state if required
    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  updateIdentitySurveyData(int index, String key, dynamic value,
      {bool? isUpdateUI = false,
      bool isFileModified = false,
      bool isFile = false}) {
    if (key == "name_or_trade_name") {
      value = replaceWithFrenchApostrophe(value);
    }

    state.list![index].identifyFormPostData?['detail'][key] = value;

    // Emit the updated state if required
    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  showReportMenu(user, startDate, endDate) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));

      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        emit(state.copyWith(reportData: {}, cadState: ProcessState.done));
      } else {
        var body = {"user": user, "start_date": startDate, "end_date": endDate};
        var res = await ApiHelper().getReportMenuData(body);
        emit(state.copyWith(reportData: res, cadState: ProcessState.done));
      }
    } on ApiFailure catch (e) {
      debugPrint("showReportMenu error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await showReportMenu(user, startDate, endDate);
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        debugPrint("showReportMenu ${e.message.toString()}");
        getCtx();
      }
    } catch (error) {
      debugPrint("showReportMenu ${error.toString()}");
    }
    return [];
  }


  getUserSections() async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));

      List<ConnectivityResult> connectivityStatus =
      await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        var sectionJson = await rootBundle.loadString('assets/sections/section.json');
       var sectionsData = json.decode(sectionJson);

        emit(state.copyWith(userSections:sectionsData,cadState: ProcessState.done));
      } else {
        var res = await ApiHelper().getSectionByUser();
        emit(state.copyWith(userSections: res, cadState: ProcessState.done));
      }
    } on ApiFailure catch (e) {
      debugPrint("user sections error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getUserSections();
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
        emit(state.copyWith( cadState: ProcessState.done));

      } else {
        debugPrint("user sections ${e.message.toString()}");
        getCtx();
        emit(state.copyWith( cadState: ProcessState.done));

      }
    } catch (error) {
      debugPrint("user sections ${error.toString()}");
      emit(state.copyWith( cadState: ProcessState.done));

    }
    return [];
  }

  getSaidFilterOptions(String region) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading, saidFilterOptions: []));

      List<ConnectivityResult> connectivityStatus =
      await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        state.saidFilterOptions = [];
      } else {
        var res = await ApiHelper().getSaidFilterOptions(region);
        emit(state.copyWith(saidFilterOptions: res));
        await Future.delayed(const Duration(microseconds: 100));
        emit(state.copyWith(cadState: ProcessState.done));
      }
    } on ApiFailure catch (e) {
      debugPrint("user sections error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getUserSections();
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
        emit(state.copyWith( cadState: ProcessState.done));

      } else {
        debugPrint("user sections ${e.message.toString()}");
        getCtx();
        emit(state.copyWith( cadState: ProcessState.done));

      }
    } catch (error) {
      debugPrint("user sections ${error.toString()}");
      emit(state.copyWith( cadState: ProcessState.done));

    }
    return [];
  }

  removeFiles(int index, value) {
    state.list![index].formPostData?['files'].remove(value);
    emit(state.copyWith(list: state.list));
  }

  removeIdFiles(int index, value) {
    state.list![index].identifyFormPostData?['files'].remove(value);
    emit(state.copyWith(list: state.list));
  }

  String getFileName(String filePath) {
    return filePath.split('/').last;
  }

  getRouteForMap(profile,Position start,LatLng end) async {
    if(state.connectionStatus==ConnectivityStatus.online){
      RouteResponse responseRoute=await ApiHelper().getRouteMaps(profile, start, end);
      emit(state.copyWith(routesResponses: responseRoute));
    }

  }
  void removeAbsentOfActivityFiles(int index) {
    final currentFiles = List<FileAttachment>.from(state.absentOfActivity?.files ?? []);

    if (index >= 0 && index < currentFiles.length) {
      currentFiles.removeAt(index);

      emit(
        state.copyWith(
          absentOfActivity: state.absentOfActivity?.copyWith(
            files: currentFiles,
          ),
        ),
      );
    }
  }

  String isAbsence() {
    return state.selectedSurveyType == SurveyType.absenceOfActivity
        ? 'Yes'
        : 'No';
  }
  String isIdentification() {
    return state.selectedSurveyType == SurveyType.identification
        ? '1'
        : '0';
  }

  getSurveyStatus(){
    switch(state.selectedSurveyStatus){
      case 'Toutes':
        return null;
        case 'Visitees':
         return 'true';
       case 'A Visiter':
         return 'false';
    }
  }


  String isBusinessControl() {
    return state.selectedSurveyType == SurveyType.control
        ? '1'
        : '0';
  }


  void clearAbsentOfActivityFiles() {
    if (state.absentOfActivity == null) return;

    emit(
      state.copyWith(
        absentOfActivity: state.absentOfActivity!.copyWith(
          files: [],
        ),
      ),
    );
  }


  void addFileToAbsentOfActivity(FileAttachment file) {
    final current = state.absentOfActivity;

    final updatedFiles = [...?current?.files, file];

    final updatedData = (current ?? AbsentOfActivity(
      doctype: "",
      name: "",
      detail: ParcelDetail(
        isAbsenceOfEconomicActivity: "",
        details: "",
        status: ""
      ),
      files: [],
    )).copyWith(files: updatedFiles);

    emit(state.copyWith(absentOfActivity: updatedData));
  }


   addAbsentOfActivity({name,text,String? isAbsentOfEconomicActivity, String? status}){
    final data = state.absentOfActivity;

    final newDetail = (data?.detail ?? ParcelDetail(
      isAbsenceOfEconomicActivity: "",
      details: "",
      status: ""
    )).copyWith(
      isAbsenceOfEconomicActivity: isAbsentOfEconomicActivity,
      details: text,
      status: status
    );

    final List<FileAttachment> newFiles = [...?data?.files];

    final updatedData = (data ?? AbsentOfActivity(
      doctype: "",
      name: "",
      detail: newDetail,
      files: [],
    )).copyWith(
      doctype: "Cadastral Parcel",
      name: name,
      detail: newDetail,
      files: newFiles,
    );
    emit(state.copyWith(absentOfActivity: updatedData));
  }

  updateFiles(int index, dynamic value,
      {String? key,
      bool? isIdFormFile = false,
      bool? isUpdateUI = false,
      bool isFileModified = false,
      bool isFile = false}) {
    if (isFile) {
      if (isIdFormFile == true) {
        state.list![index].identifyFormPostData?['files'] ??= [];
        state.list![index].identifyFormPostData?['files'].add(value);
      } else {
        state.list![index].formPostData?['files'] ??= [];
        state.list![index].formPostData?['files'].add(value);
      }
    }

    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  void updateEstablishments(int index, String parentKey, int tableCountIndex,
      String key, dynamic value,
      {bool? isUpdateUI = false}) {
    // Check if the key is for secondary activities or establishments
    if ((state.list ?? []).isNotEmpty) {
      state.list![index].formPostData?['detail'][parentKey][tableCountIndex]
          [key] = value;
    }

    // Emit updated state if required
    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  setMandatoryField(String fieldName, bool isRequired, {required int index}) {
    state.templateData?.customTemplateData?[index].fields?.forEach((element) {
      if (element.fieldName == fieldName) {
        element.required = isRequired ? 1 : 0;
      }
    });
    emit(state.copyWith(templateData: state.templateData));
  }

  disableFields(String fieldName, bool isDisabled) {
    state.identificationTemplateData?.data?.docs![0].fields?.forEach((element) {
      if (element.fieldName == fieldName) {
        element.disable = isDisabled ? 1 : 0;
      }
    });
    emit(state.copyWith(
        identificationTemplateData: state.identificationTemplateData));
  }

  disableEnterpriseFields(String fieldName, bool isDisabled,int index,{isUpdateUi,bool? isRemoveMandatory}) {
    state.templateData?.customTemplateData?[index].fields?.forEach((element) {
      if (element.fieldName == fieldName) {

        if(isDisabled){
          element.hidden=1;
          element.required=0;
        }
        else{
          element.hidden=0;
          if(isRemoveMandatory??false){
            element.required=0;
          }
          else{
            element.required=1;
          }

        }

      }
    });
    if(isUpdateUi) {
      emit(state.copyWith(
        templateData: state.templateData));
    }
  }

  Future<List> getRegionCount(user) async {
    try {
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (!connectivityStatus.contains(ConnectivityResult.none)) {
        Map<String, dynamic> res = await ApiHelper().getRegionsCount(user);

        emit(state.copyWith(regionCounts: res));
      }
    } on ApiFailure catch (e) {
      debugPrint("getRegionCount error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getRegionCount(user);
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        debugPrint("getRegionCount ${e.message.toString()}");
        getCtx();
      }
    } catch (error) {
      debugPrint("getRegionCount ${error.toString()}");
    }
    return [];
  }

  Future<List> getMunicipalitiesRegion() async {
    try {
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        state.municipalitiesRegions = [];
      } else {
        var res = await ApiHelper().municipalityList();
        emit(state.copyWith(municipalitiesRegions: res));
      }
    } on ApiFailure catch (e) {
      debugPrint("getMunicipalityList error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getMunicipalitiesRegion();
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        debugPrint("getMunicipalityList ${e.message.toString()}");
        getCtx();
      }
    } catch (error) {
      debugPrint("getMunicipalityList ${error.toString()}");
    }
    return [];
  }

  Future<List<String>> getParcelNumbers(section) async {
    try {
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        state.parcelNumbers = [];
        emit(state.copyWith(parcelNumbers: state.parcelNumbers));
      } else {
        getCtx()!.read<SurveyCubit>().state.parcelNumbers = [];
        emit(state.copyWith(parcelNumbers: state.parcelNumbers));

        List<dynamic> res = await ApiHelper().parcelNumbersList(section);

        List<String> result = res
            .map((e) {
          final section = e['section']?.toString();
          final parcel = e['cadastral_parcel_number']?.toString();
          if (parcel != null && parcel.isNotEmpty) {
            return "$section-$parcel";
          }
          return null; // skip invalid ones
        })
            .whereType<String>() // remove nulls
            .toSet()             // remove duplicates
            .toList()
          ..sort();

        state.parcelNumbers = result;
        emit(state.copyWith(parcelNumbers: state.parcelNumbers));
      }
    } on ApiFailure catch (e) {
      debugPrint("getParcelNumbers error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getParcelNumbers(section);
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        debugPrint("getParcelNumbers ${e.message.toString()}");
        getCtx();
      }
    } catch (error) {
      debugPrint("getParcelNumbers ${error.toString()}");
    }
    return [];
  }

  emptyData() {
    state.list = [];
    emit(state.copyWith(
        list: state.list, createSurveyProcessState: ProcessState.none));
  }

  clearDataOnLogout(){
    state.mapCadastralParcel?.data?.clear();
    state.mapEnterpriseData?.message?.clear();
    emit(state.copyWith(mapCadastralParcel:state.mapCadastralParcel,mapEnterpriseData: state.mapEnterpriseData,spatialTree: RTree() ));
  }

  Future<GeoSpatialData?> getGeoSpatialData(body) async {
    try {
      var long = body["long"];
      var lat = body["lat"];
      var res = await ApiHelper().geoMapSpatialData(body);

      if (res != null) {
        if (res.message?.cadastralParcel?.isNotEmpty ?? false) {
          await createGeoCadPlot(data: res, lat: lat, long: long, getCtx()!.read<AuthCubit>().state.userData?.data?.email ??"", getCtx()!.read<AuthCubit>().state.userData?.data?.roles??[] );
        }
      }
      return res;
    } on ApiFailure catch (e) {
      debugPrint("getGeoSpatialData error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getGeoSpatialData(body);
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        if (e.message.contains('GeocoderUnavailable')) {
          return null;
        } else {
          toast(getCtx()!, e.message, isError: true);
        }
        getCtx();
      }
    } catch (error) {
      debugPrint("getGeoSpatialData ${error.toString()}");
    }
    return null;
  }

  Future<GeoSpatialData?> getTouchCadastralData(body) async {
    try {
      var res = await ApiHelper().geoMapSpatialData(body);

      if (res != null) {
        var queryParameters;
        if (res.message?.cadastralParcel?.isNotEmpty ?? false) {
          var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;
          if ((res.message?.number ?? "").isEmpty) {

            queryParameters = {
              'fields': jsonEncode(['*']),
              'filters': jsonEncode([
                [
                  'cadastral_parcel',
                  'like',
                  '%${res.message?.cadastralParcel}%'
                ]
              ]),
              'user': user,

            };
          } else {
            queryParameters = {
              'fields': jsonEncode(['*']),
              'filters': jsonEncode([
                ['cadastral_parcel', 'like', res.message?.cadastralParcel]
              ]),
              'user': user,

            };
          }

          var response = await ApiHelper().getSurveyData(queryParameters);
          emit(state.copyWith(mapCadastralParcel: response));
        }
      }
      return res;
    } on ApiFailure catch (e) {
      debugPrint("getGeoSpatialData error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getTouchCadastralData(body);
        getCtx();
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        if (e.message.contains('GeocoderUnavailable')) {
          return null;
        } else {
          toast(getCtx()!, e.message, isError: true);
        }
        getCtx();
      }
    } catch (error) {
      debugPrint("getGeoSpatialData ${error.toString()}");
    }
    return null;
  }

  getAllLayers() async {
    try {
      var res = await ApiHelper().geoServerLayers();
      return res['data'];
    } on ApiFailure catch (e) {
      debugPrint("getGeoLayersData error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getAllLayers();
        getCtx();
      } else {
        toast(getCtx()!, e.message, isError: true);
        getCtx();
      }
    } catch (error) {
      debugPrint("getGeoServerLayers ${error.toString()}");
    }
    return null;
  }

  createAbsentOfActivityDetails(CadastralData cadastralParcel) async {
    try {

      if(state.connectionStatus == ConnectivityStatus.offline){
        emit(state.copyWith(createAbsentOfActivityState: ProcessState.loading));

        var body=AbsentOfActivity(
          doctype:  state.absentOfActivity?.doctype??"",
          name: state.absentOfActivity?.name??"",
          detail: state.absentOfActivity?.detail,
          files: state.absentOfActivity?.files??[],
        );
        print(body);
        await DbHelper().saveAbsentOfEconomicActivity(cadName: cadastralParcel.name??"",economicActivityBody: body);

        cadastralParcel.isAbsenceOfEconomicActivity=state.absentOfActivity?.detail?.isAbsenceOfEconomicActivity;
        cadastralParcel.details=state.absentOfActivity?.detail?.details;
        cadastralParcel.attachments=state.absentOfActivity?.files??[];
        state.absentOfActivity=null;
        emit(state.copyWith(absentOfActivity: state.absentOfActivity,createAbsentOfActivityState: ProcessState.done,cadastralParcel: state.cadastralParcel));
        return true;


      }
      else if (state.connectionStatus == ConnectivityStatus.online) {
        emit(state.copyWith(createAbsentOfActivityState: ProcessState.loading));

        var body=AbsentOfActivity(
            doctype:  state.absentOfActivity?.doctype??"",
            name: state.absentOfActivity?.name??"",
            detail: state.absentOfActivity?.detail,
            files: state.absentOfActivity?.files??[],
        );
        print(body);
        
        var json=body.toJson();

        var res= await ApiHelper().createAbsentOfActivity(json);
        state.absentOfActivity=null;
        cadastralParcel.isAbsenceOfEconomicActivity=res['is_absence_of_economic_activity'];
        cadastralParcel.details=res['details'];
        cadastralParcel.attachments=res['files'].map((f)=> f['file_url']).toList();
        cadastralParcel.modified=res['modified'];
        emit(state.copyWith(absentOfActivity: state.absentOfActivity,createAbsentOfActivityState: ProcessState.done,cadastralParcel: state.cadastralParcel));
        return res;
      }

    }
      on ApiFailure catch (e) {
        if (e.code == 401) {
          // don’t emit error here
          await getCtx()!.read<AuthCubit>().refreshToken();
          // retry and await it
          return await createAbsentOfActivityDetails(cadastralParcel);
        } else if (e.code == 403) {
          emit(state.copyWith(createAbsentOfActivityState: ProcessState.error));
          toast(getCtx()!, tr("unauthorized"), isError: false);
          debugPrint("User do not have permission to access this api");
        } else {
          emit(state.copyWith(createAbsentOfActivityState: ProcessState.error));
          getCtx();
        }
    }
    catch (e) {
      emit(state.copyWith(createAbsentOfActivityState: ProcessState.error));

      print(e.toString());
    } finally {
      // emit(state.copyWith(getTemplateProcessState: ProcessState.none));
    }
  }

  updateAbsentOfActivityToServer(body) async {
    try{
      // emit(state.copyWith(getTemplateProcessState: ProcessState.loading));
      var json=body.toJson();
      var res= await ApiHelper().createAbsentOfActivity(json);
      // emit(state.copyWith(getTemplateProcessState: ProcessState.done));
      return res;

    }on ApiFailure catch(e){
      emit(state.copyWith(cadState: ProcessState.error));
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        updateAbsentOfActivityToServer(body);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));

      print(e.toString());
    }


  }

  getEnterpriseMapData({String? name}) async {
    emit(state.copyWith(getTemplateProcessState: ProcessState.loading));
    try {
      if (state.connectionStatus == ConnectivityStatus.online) {
        List<List<dynamic>> filters = List.from(state.currentFilter ?? [])
            .map((item) => List.from(item))
            .toList();
        for (var item in filters) {
          item.insert(0, "Cadastral Parcel");
        }

        print(state.currentFilter);
        print(filters);
        var queryParameters = {
          'doctype': "Enterprise",
          'fields': jsonEncode([
            "status",
            "name",
            "section",
            "latitude",
            "longitude",
            "cadastral_parent"
          ]),
          'filters': name != null
              ? jsonEncode([
                  ["Cadastral Parcel", "name", '=', name]
                ])
              : jsonEncode(filters),
        };
        var res = await ApiHelper().getEnterpriseMapData(queryParameters);
        if (name == null) {
          emit(state.copyWith(
              getTemplateProcessState: ProcessState.done,
              mapEnterpriseData: res));
        } else {
          emit(state.copyWith(
              getTemplateProcessState: ProcessState.done,
              cadastralMapEnterpriseData: res));
        }
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getEnterpriseMapData(name: name);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));

      print(e.toString());
    } finally {
      emit(state.copyWith(getTemplateProcessState: ProcessState.none));
    }
  }
  getEnterpriseIdentificationMapData({String? name}) async {
    emit(state.copyWith(getTemplateProcessState: ProcessState.loading));
    try {
      if (state.connectionStatus == ConnectivityStatus.online) {
        List<List<dynamic>> filters = List.from(state.currentFilter ?? [])
            .map((item) => List.from(item))
            .toList();
        for (var item in filters) {
          item.insert(0, "Cadastral Parcel");
        }

        print(state.currentFilter);
        print(filters);
        var queryParameters = {
          'doctype': "Enterprise Identification",
          'fields': jsonEncode([
            "status",
            "name",
            "section",
            "latitude",
            "longitude",
            "cadastral_parent"
          ]),
          'filters': name != null
              ? jsonEncode([
            ["Cadastral Parcel", "name", '=', name]
          ])
              : jsonEncode(filters),
        };
        var res = await ApiHelper().getEnterpriseMapData(queryParameters);
        var data=state.mapEnterpriseData;
        data?.message?.addAll(res.message??[]);
        // data
        if (name == null) {
          emit(state.copyWith(
              getTemplateProcessState: ProcessState.done,
              mapEnterpriseData: data));
        } else {
          emit(state.copyWith(
              getTemplateProcessState: ProcessState.done,
              cadastralMapEnterpriseData: res));
        }
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getEnterpriseMapData(name: name);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));

      print(e.toString());
    } finally {
      emit(state.copyWith(getTemplateProcessState: ProcessState.none));
    }
  }

  Future<CadestralSurveyData?> getCadastralParcelsForMapView({filter}) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        CadestralSurveyData? surveyData = await DbHelper().getSurveyList();

        // if (surveyData?.data != null) {
        //   if (sort == "creation asc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
        //   } else if (sort == "creation desc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
        //   }
        // }

        if (surveyData != null) {
          emit(state.copyWith(
              cadState: ProcessState.done, cadastralParcel: surveyData));
        } else {
          toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
        }
      } else {
        emit(state.copyWith(cadState: ProcessState.loading));
        Map<String, String>? queryParameters;

        queryParameters = {
          'fields': jsonEncode(['*']),
          // 'filters': jsonEncode(state.currentFilter),
          'limit_start': '0',
          'limit_page_length': '*',
          'order_by': 'creation desc',
        };
        if(filter!=null){
          queryParameters['filters']=jsonEncode([["modified", ">=", filter.toString()]]);
        }
        var res = await ApiHelper().getSurveyDataForMap(queryParameters);
        final updatedList = state.mapCadastralParcel?.data ?? [];
          updatedList.addAll(res.data ?? []);

        emit(state.copyWith(
          cadState: ProcessState.done,
          mapCadastralParcel: CadestralSurveyData(data: updatedList),
        ));

        state.lastPolygonsUpdatedTime=DateTime.now().toUtc().toString();
        return res;
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCadastralParcelsForMapView(filter: filter);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState: ProcessState.error));
    }
    return null;
  }

  Future<CadastralData?> getMarkerCadastralDetails(cadastralName) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        CadestralSurveyData? surveyData = await DbHelper().getSurveyList();

        // if (surveyData?.data != null) {
        //   if (sort == "creation asc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
        //   } else if (sort == "creation desc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
        //   }
        // }

        if (surveyData != null) {
          emit(state.copyWith(
              cadState: ProcessState.done, cadastralParcel: surveyData));
        } else {
          toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
        }
      } else {
        emit(state.copyWith(cadState: ProcessState.loading));
        var queryParameters;

        queryParameters = {
          'fields': jsonEncode(['*']),
          'filters': jsonEncode([
            ['name', '=', cadastralName]
          ]),
          // 'user':  getCtx()!.read<AuthCubit>().state.userData?.data?.email,
        };
        var res = await ApiHelper().getCadastral(queryParameters);
        emit(state.copyWith(
            cadState: ProcessState.done, markerCadastralDetails: res));
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getMarkerCadastralDetails(cadastralName);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState: ProcessState.error));
    }
    return null;
  }

  Future<CadestralSurveyData?> getCadastralParcelsWithFilters(
      {limitStart}) async {
    try {
      emit(state.copyWith(cadState1: ProcessState.loading));
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        CadestralSurveyData? surveyData = await DbHelper().getSurveyList();

        // if (surveyData?.data != null) {
        //   if (sort == "creation asc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
        //   } else if (sort == "creation desc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
        //   }
        // }

        if (surveyData != null) {
          emit(state.copyWith(
              cadState1: ProcessState.done, cadastralParcel: surveyData));
        } else {
          toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
        }
      } else {
        emit(state.copyWith(cadState1: ProcessState.loading));
        // Map<String, String>? queryParameters;
        // bool? containsFilter = state.currentFilter?.any((filter) =>
        // filter.contains('region') ||
        //     filter.contains('municipality') ||
        //     filter.contains('created_datetime'));
        var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;


        var queryParams;
        if(state.selectedSurveyType != null) {
          queryParams = {
          'fields': jsonEncode(['*']),
          'filters': jsonEncode(state.currentFilter),
          'user': user,
          'limit_start': limitStart??'0',
          'is_absence_of_economic_activity' : isAbsence(),
          'enterprise':isBusinessControl(),
          'enterprise_identification': isIdentification(),
          'limit_page_length': '5',
          'order_by': state.selectedSortOption == "ascending" ? 'creation asc' : 'creation desc',
            'said': state.saidList != null ? jsonEncode(state.saidList) :[],
          // 'visited' : getSurveyStatus()
          // Add the filters to query parameters
        };
        }else{
          queryParams = {
            'fields': jsonEncode(['*']),
            'filters': jsonEncode(state.currentFilter),
            'user': user,
            'limit_start': limitStart??'0',
            'limit_page_length': '5',
            'said': state.saidList != null ? jsonEncode(state.saidList) :[],
            'order_by': state.selectedSortOption == "ascending" ? 'creation asc' : 'creation desc',
            // 'visited' : getSurveyStatus()
            // Add the filters to query parameters
          };
        }
        if (state.isVisited != null) {
          queryParams['visited'] = state.isVisited.toString();
        }
        var res = await ApiHelper().getSurveyData(queryParams);
        emit(state.copyWith(cadState1: ProcessState.done, cadastralParcel: res, toVisitCount: res.toVisitCount, visitedCount: res.visitedCount, cpTotalCount: res.cpTotalCount ));
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState1: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCadastralParcelsWithFilters(limitStart: limitStart);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState1: ProcessState.error));
    }
    return null;
  }

  Future<CadestralSurveyData?> getCadastralParcels({filters,isFirst = false}) async {
    try {
      if( !isFirst) {
        emit(state.copyWith(cadState1: ProcessState.loading));
      }
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        CadestralSurveyData? surveyData = await DbHelper().getSurveyList();

        // if (surveyData?.data != null) {
        //   if (sort == "creation asc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
        //   } else if (sort == "creation desc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
        //   }
        // }

        if (surveyData != null) {
          emit(state.copyWith(
              cadState1: ProcessState.done, cadastralParcel: surveyData));
        } else {
          toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
        }
      } else {
        if(!isFirst) {
          emit(state.copyWith(cadState1: ProcessState.loading));
        }
        Map<String, dynamic> queryParameters;
        var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;
        if(state.selectedSurveyType != null) {
          queryParameters = {
            'fields': jsonEncode(['*']),
            'filters': jsonEncode(filters ?? []),
            'user': user,
            'limit_start': '0',
            'said': state.saidList != null ? jsonEncode(state.saidList) :[],
            'is_absence_of_economic_activity': isAbsence(),
            'enterprise': isBusinessControl(),
            'enterprise_identification': isIdentification(),
            'limit_page_length': '5',
            'order_by': 'creation desc',
            // 'visited': state.isVisited.toString().isEmpty? state.isVisited.toString() : getSurveyStatus()
          };
        }else{
          queryParameters = {
            'fields': jsonEncode(['*']),
            'filters': jsonEncode(filters ?? []),
            'user': user,
            'limit_start': '0',
            'said': state.saidList != null ? jsonEncode(state.saidList) :[],
            'limit_page_length': '5',
            'order_by': 'creation desc',
            // 'visited': state.isVisited.toString().isEmpty? state.isVisited.toString() : getSurveyStatus()
          };
        }
        if (state.isVisited != null) {
          queryParameters['visited'] = state.isVisited.toString();
        }
        var res = await ApiHelper().getSurveyData(queryParameters);
        await DbHelper().setSurveyList(res);
        emit(state.copyWith(cadState1: ProcessState.done, cadastralParcel: res));
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState1: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCadastralParcels(filters: filters);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState1: ProcessState.error));
    }
    return null;
  }

  Future<CadestralSurveyData?> getCadastralParcelsWithPagination(
      limitStart,region) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        CadestralSurveyData? surveyData = await DbHelper().getSurveyList();

        // if (surveyData?.data != null) {
        //   if (sort == "creation asc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
        //   } else if (sort == "creation desc") {
        //     surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
        //   }
        // }

        if (surveyData != null) {
          emit(state.copyWith(
              cadState: ProcessState.done, cadastralParcel: surveyData));
        } else {
          toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
        }
      } else {
        emit(state.copyWith(cadState: ProcessState.loading));
        var queryParameters;
        var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;

        queryParameters = {
          'fields': jsonEncode(['*']),
          'filters': jsonEncode([ ["region", "like", region], ...(state.currentFilter ?? []) ]),
          'user': user,
          'is_absence_of_economic_activity' : isAbsence(),
          'enterprise':isBusinessControl(),
          'enterprise_identification': isIdentification(),
          'limit_start': limitStart,
          'said': state.saidList != null ? jsonEncode(state.saidList) :[],
          'limit_page_length': '5',
          'order_by': 'creation desc',
        };
        if (state.isVisited != null) {
          queryParameters['visited'] = state.isVisited.toString();
        }
        var res = await ApiHelper().getSurveyData(queryParameters);
        state.cadastralParcel?.data?.addAll(res.data ?? []);
        print(state.cadastralParcel?.data?.length);
        emit(state.copyWith(
            cadState: ProcessState.done,
            cadastralParcel: state.cadastralParcel));
      }
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCadastralParcelsWithPagination(limitStart,region);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState: ProcessState.error));
    }
    return null;
  }

  // Future<CadestralSurveyData?> getCadastralSurveyData({ bool? isMap,List? filter,String? limitStart,String? sort,String? pageLimit,params}) async {
  //   try {
  //
  //     emit(state.copyWith(cadState: ProcessState.loading));
  //     List<ConnectivityResult> connectivityStatus = await ConnectivityService().getConnectivityStatus();
  //
  //     if (connectivityStatus.contains(ConnectivityResult.none)) {
  //       // No internet connection, fetch data from the local database
  //       CadestralSurveyData? surveyData = await DbHelper().getSurveyList();
  //
  //       if (surveyData?.data != null) {
  //         if (sort == "creation asc") {
  //           surveyData?.data!.sort((CadastralData a, CadastralData b) => a.creation!.compareTo(b.creation!)); // Ascending order
  //         } else if (sort == "creation desc") {
  //           surveyData?.data!.sort((CadastralData a, CadastralData b) => b.creation!.compareTo(a.creation!)); // Descending order
  //         }
  //       }
  //
  //       if (surveyData != null) {
  //         emit(state.copyWith(
  //             cadState: ProcessState.done, cadastralParcel: surveyData));
  //       } else {
  //         toast(getCtx(getCtx())!, tr("noInternet"), isError: true);
  //       }
  //     } else {
  //       (limitStart==null)?emit(state.copyWith(cadState: ProcessState.loading)):emit(state.copyWith(cadState: ProcessState.none));
  //       Map<String, String>? queryParameters;
  //
  //
  //       queryParameters = {
  //         'fields': jsonEncode(['*']),
  //         'filters': jsonEncode(state.currentFilter),
  //         'limit_start': limitStart ?? '0',
  //         'limit_page_length': pageLimit ?? '5',
  //         'order_by': sort ?? 'creation desc',
  //
  //       };
  //
  //       var mapRes;
  //       var res;
  //       if(isMap==true){
  //          mapRes= await ApiHelper().getSurveyData(params);
  //       }
  //       else{
  //         res = await ApiHelper().getSurveyData((params ==null)?queryParameters:params);
  //       }
  //       bool? containsFilter = state.currentFilter?.any((filter) =>
  //       filter.contains('region') ||
  //           filter.contains('municipality') ||
  //           filter.contains('created_datetime'));
  //
  //       if(containsFilter==true){
  //       state.filterOn=true;
  //       var filterParams = {
  //         'fields': jsonEncode(['*']),
  //         'filters': jsonEncode(state.currentFilter),
  //         'limit_start': limitStart??'0',
  //         'limit_page_length':'*',
  //         'order_by': sort??'creation desc',
  //         // Add the filters to query parameters
  //       };
  //       mapRes=await ApiHelper().getSurveyData(filterParams);
  //       }
  //       else{
  //         state.filterOn=false;
  //       }
  //       if(int.parse(limitStart??'0')>0){
  //         state.cadastralParcel?.data?.addAll(res.data??[]);
  //         print(state.cadastralParcel?.data?.length);
  //
  //       }
  //       else{
  //         /// await getCadastralCount();
  //       }
  //       if (state.currentFilter?.length==0) {
  //         await DbHelper().setSurveyList(res);
  //       }
  //       emit(state.copyWith(cadState: (limitStart==null)?ProcessState.done:ProcessState.none, cadastralParcel:(limitStart!=null && int.parse(limitStart)>0)?state.cadastralParcel:res,mapCadastralParcel: mapRes ));
  //     }
  //   } on ApiFailure catch (e) {
  //     emit(state.copyWith(cadState: ProcessState.error));
  //     debugPrint("cadastralParcel error ${e.message.toString()}");
  //     if (e.code == 401) {
  //
  //         await getCtx()!.read<AuthCubit>().refreshToken();
  //         getCtx();
  //
  //     }
  //     else if(e.code == 403){
  //       toast(getCtx()!,tr("unauthorized"),isError: false);
  //       debugPrint("User do not have permission to access this api");
  //     }
  //     else {
  //       getCtx();
  //     }
  //   } catch (error) {
  //     debugPrint("cadastralParcel ${error.toString()}");
  //   } finally {
  //     emit(state.copyWith(cadState: ProcessState.error));
  //   }
  //   return null;
  // }
  getCadastralCount() async {
    var cadBody = {
      'doctype': 'Cadastral Parcel',
      'distinct': 'False',
      'filters': state.currentFilter
    };
    var countRes = await ApiHelper().getCount(cadBody);
    state.cadCount = countRes;

    emit(state.copyWith(cadCount: state.cadCount));
  }

  Future<EnterPriseDetailData?> getEnterPriseData(
      {String? filter, bool isAddSurvey = false, String? docType}) async {
    try {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.loading));
      Map<String, String>? queryParameters;
      if (filter != null) {
        // Filters and Fields
        queryParameters = {
          'fields': jsonEncode(['*']), // Request all fields
          'doctype': docType ?? "Enterprise", // Request all fields
          'filters': jsonEncode([
            ['cadastral_parent', '=', filter]
          ])
        };
      } else {
        queryParameters = {
          'fields': jsonEncode(['*']), // Request all fields
          'doctype': docType ?? 'Enterprise',
          'filters': jsonEncode([
            ['cadastral_parent', '=', null]
          ])
        };
      }

      var res = await ApiHelper().getEnterPrise(queryParameters);

      emit(state.copyWith(
          enterPriseLoadingState: ProcessState.done, enterPriseData: res));
      return res;
    } on ApiFailure catch (e) {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
      debugPrint("Enterprise error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getEnterPriseData(filter: filter, isAddSurvey: isAddSurvey);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("EnterPrise ${error.toString()}");
    } finally {
      // emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
    }
    return null;
  }

  Future<EnterPriseIdentificationDetailData?> getIdentificationEnterPriseData(
      {String? filter, bool isAddSurvey = false, String? docType}) async {
    try {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.loading));
      Map<String, String>? queryParameters;
      if (filter != null) {
        // Filters and Fields
        queryParameters = {
          "fields": jsonEncode(["*"]), // Request all fields
          "doctype":
              docType ?? "Enterprise Identification", // Request all fields
          "filters": jsonEncode([
            ["cadastral_parent", '=', filter]
          ])
        };
      } else {
        queryParameters = {
          'fields': jsonEncode(['*']), // Request all fields
          'doctype':
              docType ?? 'Enterprise Identification', // Request all fields
          'filters': jsonEncode([
            ['cadastral_parent', '=', null]
          ])
        };
      }

      var res = await ApiHelper().getIdentificationEnterPrise(queryParameters);

      emit(state.copyWith(
          enterPriseLoadingState: ProcessState.done,
          identificationEnterPriseData: res));
      return res;
    } on ApiFailure catch (e) {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
      debugPrint("Enterprise error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await getIdentificationEnterPriseData(
            filter: filter, isAddSurvey: isAddSurvey);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("EnterPrise Identification ${error.toString()}");
    } finally {
      // emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
    }
    return null;
  }

  getTemplatesForEnterprise()async{
    // Read the file as a string
    final jsonString =
        await rootBundle.loadString('assets/template_json/templates.json');

    // Parse the JSON string
    final jsonData = json.decode(jsonString);
    var res = Template.fromJson(jsonData);

    emit(state.copyWith(templateData: res));

    // Process each field asynchronously
    for (var e in state.templateData?.data?.docs![0].fields ?? []) {
      if (e.fieldType?.toLowerCase() == "link" &&
          e.fieldName != "cadastral parent") {
        // String filter = '';
        var jsonString = '';
        if (e.fieldName == "legal_form") {
          jsonString = await rootBundle
              .loadString('assets/template_json/legal_form_template.json');
          var data = json.decode(jsonString);

          var res = EnterPriseLegalForm.fromJson(data);
          state.dataRes = res;
        } else if (e.fieldName == "tax_regime") {
          jsonString = await rootBundle
              .loadString('assets/template_json/tax_regime_template.json');
          var data = json.decode(jsonString);
          var res = EnterPriseLegalForm.fromJson(data);
          e.enterPriseLegalForm = res;
        } else if (e.fieldName == "main_activity") {
          jsonString = await rootBundle.loadString(
              'assets/template_json/main_activity_template.json');
          var data = json.decode(jsonString);
          var res = EnterPriseLegalForm.fromJson(data);
          state.mainActivityRes = res;
        } else if (e.fieldName == "activity_type") {
          jsonString = await rootBundle.loadString(
              'assets/template_json/activity_type_template.json');
          var data = json.decode(jsonString);
          var res = EnterPriseLegalForm.fromJson(data);
          e.enterPriseLegalForm = res;
        }
      } else if (e.fieldType?.toLowerCase() == "table") {
        // Fetch secondary activities data from API
        var jsonString = '';
        if (e.options![0] == 'Main Customer') {
          jsonString = await rootBundle.loadString(
              'assets/template_json/main_customer_template.json');
        }
        if (e.options![0] == 'Main suppliers') {
          jsonString = await rootBundle.loadString(
              'assets/template_json/main_suppliers_template.json');
        }
        if (e.options![0] == 'Enterprise Secondary Activities') {
          jsonString = await rootBundle.loadString(
              'assets/template_json/enterprise_secondary_activities_template.json');
        }
        if (e.options![0] == 'Enterprise Establishment') {
          jsonString = await rootBundle.loadString(
              'assets/template_json/enterprise_establishment_template.json');
        }
        var tableData = json.decode(jsonString);
        var res = Template.fromJson(tableData);
        e.templateTableData = res.data;
      }
    }
    emit(state.copyWith(
        templateData: state.templateData,
        dataRes: state.dataRes,
        mainActivityRes: state.mainActivityRes,
      ));
  }

  getTemplateData(BuildContext context, [String? cadName]) async {
    try {
      emit(state.copyWith(getTemplateProcessState: ProcessState.loading));
      // Check for connectivity status
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        var data = await DbHelper().getTemplateDataLocal();
        var prevData = await DbHelper().getEnterprise(cadName ?? "");
        var prevIdData =
            await DbHelper().getIdentityEnterprise(cadName: cadName ?? "");
        state.list = [];
        if (prevData?.isNotEmpty) {
          for (var el in prevData) {
            state.list?.add(EnterPriseData(
              companyName: el['detail']['name_or_business_name'],
              formPostData: el,
              identifyFormPostData: {
                "doctype": "Enterprise Identification",
                "detail": {}
              },
            ));
          }
        }
        if (prevIdData?.isNotEmpty) {
          for (var el in prevIdData) {
            state.list?.add(EnterPriseData(
              companyName: el['detail']['name_or_trade_name'],
              formPostData: {"doctype": "Enterprise", "detail": {}},
              identifyFormPostData: el,
            ));
          }
        }
        emit(state.copyWith(
            list: state.list,
            templateData: data,
            getTemplateProcessState:
                data != null ? ProcessState.done : ProcessState.error));

        if (data != null) {
          emit(state.copyWith(
              templateData: data, getTemplateProcessState: ProcessState.done));
          return true; // Successfully fetched data from local DB
        } else {
          emit(state.copyWith(getTemplateProcessState: ProcessState.error));
          toast(getCtx()!, tr("noInternet"), isError: true);
          return false;
        }
      } else {
        if (cadName != null) {
          EnterPriseDetailData? enterpriseData =
              await getEnterPriseData(filter: cadName, isAddSurvey: true);

          EnterPriseIdentificationDetailData? enterpriseIdentificationData =
              await getIdentificationEnterPriseData(
                  filter: cadName, docType: "Enterprise Identification");

          print(enterpriseData);

          state.list = [];

          var unsavedEnterprise =
              await DbHelper().getUnsavedEnterprises("unsaved", cadName);
          Map<String, Map<dynamic, dynamic>> unsavedEnterpriseMap = {
            for (var el in unsavedEnterprise)
              el['detail']['name_or_business_name']: el
          };
          var unsavedIdentityEnterprise = await DbHelper()
              .getUnsavedEnterprises("unsavedIdentity", cadName);
          Map<String, Map<dynamic, dynamic>> unsavedIdentityEnterpriseMap = {
            for (var el in unsavedIdentityEnterprise)
              el['detail']['name_or_trade_name']: el
          };

          enterpriseData?.data?.forEach((e) {
            if (!unsavedEnterpriseMap.containsKey(e.nameOrBusinessName)) {
              state.list?.add(EnterPriseData(
                companyName: e.nameOrBusinessName,
                formPostData: {"doctype": "Enterprise", "detail": e.toJson()},
                identifyFormPostData: {
                  "doctype": "Enterprise Identification",
                  "detail": {}
                },
              ));
            }
          });

          if ((enterpriseIdentificationData?.data ?? []).isNotEmpty) {
            enterpriseIdentificationData?.data?.forEach((e) {
              if (!unsavedIdentityEnterpriseMap
                  .containsKey(e.nameOrTradeName)) {
                state.list?.add((
                  companyName: e.nameOrTradeName, // Placeholder name
                  formPostData: {"doctype": "Enterprise", "detail": {}},
                  identifyFormPostData: {
                    "doctype": "Enterprise Identification",
                    "detail": e.toJson()
                  },
                ));
              }
            });
          }

          for (var el in unsavedEnterprise) {
            state.list?.add(EnterPriseData(
                companyName: el['detail']['name_or_business_name'],
                formPostData: el,
                identifyFormPostData: {
                  "doctype": "Enterprise Identification",
                  "detail": {}
                }));
          }
          for (var el in unsavedIdentityEnterprise) {
            state.list?.add((
              companyName: el['detail']['name_or_trade_name'],
              formPostData: {"doctype": "Enterprise", "detail": {}},
              identifyFormPostData: el,
            ));
          }
        }

        // Read the file as a string
        final jsonString =
            await rootBundle.loadString('assets/template_json/templates.json');

        // Parse the JSON string
        final jsonData = json.decode(jsonString);
        var res = Template.fromJson(jsonData);

        emit(state.copyWith(templateData: res, list: state.list));

        // Process each field asynchronously
        for (var e in state.templateData?.data?.docs![0].fields ?? []) {
          if (e.fieldType?.toLowerCase() == "link" &&
              e.fieldName != "cadastral parent") {
            // String filter = '';
            var jsonString = '';
            if (e.fieldName == "legal_form") {
              jsonString = await rootBundle
                  .loadString('assets/template_json/legal_form_template.json');
              var data = json.decode(jsonString);

              var res = EnterPriseLegalForm.fromJson(data);
              state.dataRes = res;
            } else if (e.fieldName == "tax_regime") {
              jsonString = await rootBundle
                  .loadString('assets/template_json/tax_regime_template.json');
              var data = json.decode(jsonString);
              var res = EnterPriseLegalForm.fromJson(data);
              e.enterPriseLegalForm = res;
            } else if (e.fieldName == "main_activity") {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/main_activity_template.json');
              var data = json.decode(jsonString);
              var res = EnterPriseLegalForm.fromJson(data);
              state.mainActivityRes = res;
            } else if (e.fieldName == "activity_type") {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/activity_type_template.json');
              var data = json.decode(jsonString);
              var res = EnterPriseLegalForm.fromJson(data);
              e.enterPriseLegalForm = res;
            }
          } else if (e.fieldType?.toLowerCase() == "table") {
            // Fetch secondary activities data from API
            var jsonString = '';
            if (e.options![0] == 'Main Customer') {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/main_customer_template.json');
            }
            if (e.options![0] == 'Main suppliers') {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/main_suppliers_template.json');
            }
            if (e.options![0] == 'Enterprise Secondary Activities') {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/enterprise_secondary_activities_template.json');
            }
            if (e.options![0] == 'Enterprise Establishment') {
              jsonString = await rootBundle.loadString(
                  'assets/template_json/enterprise_establishment_template.json');
            }
            var tableData = json.decode(jsonString);
            var res = Template.fromJson(tableData);
            e.templateTableData = res.data;
          }
        }

        if (state.templateData != null) {
          await DbHelper().setTemplateDataToLocal(state.templateData);
        }

        emit(state.copyWith(
            templateData: state.templateData,
            dataRes: state.dataRes,
            mainActivityRes: state.mainActivityRes,
            getTemplateProcessState: ProcessState.done));
        return true;
      }
    } on ApiFailure catch (e) {
      debugPrint("getTemplateData error: ${e.message.toString()}");

      if (e.code == 401) {
        // Handle 401 (Unauthorized) error and refresh the token
        await getCtx()!.read<AuthCubit>().refreshToken();
        // Retry the data fetching once the token is refreshed
        return await getTemplateData(getCtx()!);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        emit(state.copyWith(getTemplateProcessState: ProcessState.error));
        // Show an error toast for other API failures

        toast(getCtx()!, e.message, isError: true);
        return false;
      }
    } catch (e) {
      emit(state.copyWith(getTemplateProcessState: ProcessState.error));
      debugPrint("getTemplateData general error: ${e.toString()}");
      // Handle other exceptions
      return false;
    }
  }

  getIdentificationTemplateData(BuildContext context, [String? cadName]) async {
    try {
      emit(state.copyWith(getTemplateProcessState: ProcessState.loading));

      // Read the file as a string
      final jsonString = await rootBundle.loadString(
          'assets/template_json/enterprise_identification_templates.json');

      // Parse the JSON string
      final jsonData = json.decode(jsonString);
      var res = IdentityTemplate.fromJson(jsonData);
      state.identificationTemplateData = res;
      emit(state.copyWith(
          identificationTemplateData: state.identificationTemplateData,
          getTemplateProcessState: ProcessState.done));
    } on ApiFailure catch (e) {
      debugPrint("getTemplateData error: ${e.message.toString()}");

      if (e.code == 401) {
        // Handle 401 (Unauthorized) error and refresh the token
        await getCtx()!.read<AuthCubit>().refreshToken();
        // Retry the data fetching once the token is refreshed
        return await getIdentificationTemplateData(getCtx()!);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        emit(state.copyWith(getTemplateProcessState: ProcessState.error));
        // Show an error toast for other API failures

        toast(getCtx()!, e.message, isError: true);
      }
    } catch (e) {
      emit(state.copyWith(getTemplateProcessState: ProcessState.error));
      debugPrint("getTemplateData general error: ${e.toString()}");
    }
  }

  void updateFields(String type) {
    var fields = state.templateData?.data?.docs?[0].fields ?? [];
    var newDataRes = state.dataRes; // Keep original reference to dataRes
    var newMainActivityRes =
        state.mainActivityRes; // Keep original reference to mainActivityRes

    for (Fields e in fields) {
      var data = e;

      if (e.fieldName == "legal_form" && e.enterPriseLegalForm != null) {
        // Create a copy of enterPriseLegalForm.data to avoid modifying the original
        List<EnterPriseLegalFormData> filteredData =
            List.from(e.enterPriseLegalForm!.data ?? []);

        if (type == "Personne morale") {
          // Keep elements where name is not "10"
          filteredData =
              filteredData.where((element) => element.name != "10").toList();
        } else {
          // Keep only elements where name is "10"
          filteredData =
              filteredData.where((element) => element.name == "10").toList();
        }

        // Update the entire EnterPriseLegalForm object, not just the data list
        newDataRes = newDataRes?.copyWith(data: filteredData);
        emit(state.copyWith(
          dataRes: newDataRes,
        ));
      } else if (data.fieldName == "main_activity" &&
          data.enterPriseLegalForm != null) {
        // Create a deep copy of the list
        List<EnterPriseLegalFormData> filteredData =
            List.from(data.enterPriseLegalForm!.data ?? []);

        if (type == "Commerce") {
          // Filter data where typeId is "2"
          filteredData =
              filteredData.where((element) => element.typeId == "2").toList();
        } else if (type == "Industrie") {
          // Filter data where typeId is "1"
          filteredData =
              filteredData.where((element) => element.typeId == "1").toList();
        } else if (type == "Services") {
          // Filter data where typeId is "3"
          filteredData =
              filteredData.where((element) => element.typeId == "3").toList();
        }

        // Update the entire EnterPriseLegalForm object for mainActivityRes
        newMainActivityRes = newMainActivityRes?.copyWith(data: filteredData);
        emit(state.copyWith(
          mainActivityRes: newMainActivityRes,
        ));
      }
    }

    // Emit the updated state with the new EnterPriseLegalForm objects
  }

  void initFields(int index) {
    var fields = state.templateData?.data?.docs?[0].fields ?? [];
    var newDataRes = state.dataRes; // Keep original reference to dataRes
    var newMainActivityRes =
        state.mainActivityRes; // Keep original reference to mainActivityRes

    for (Fields e in fields) {
      var data = e;

      if (e.fieldName == "legal_form" && e.enterPriseLegalForm != null) {
        // Create a copy of enterPriseLegalForm.data to avoid modifying the original
        List<EnterPriseLegalFormData> filteredData =
            List.from(e.enterPriseLegalForm!.data ?? []);
        var type = state.list![index].formPostData?['detail']['taxpayer_type'];
        if (type != null) {
          if (type == "Personne morale") {
            // Keep elements where name is not "10"
            filteredData =
                filteredData.where((element) => element.name != "10").toList();
          } else {
            // Keep only elements where name is "10"
            filteredData =
                filteredData.where((element) => element.name == "10").toList();
          }

          // Update the entire EnterPriseLegalForm object, not just the data list
          newDataRes = newDataRes?.copyWith(data: filteredData);
        }
        emit(state.copyWith(
          dataRes: newDataRes,
        ));
      } else if (data.fieldName == "main_activity" &&
          data.enterPriseLegalForm != null) {
        // Create a deep copy of the list
        List<EnterPriseLegalFormData> filteredData =
            List.from(data.enterPriseLegalForm!.data ?? []);
        var type = state.list![index].formPostData?['detail']["activity_type"];
        if (type != null) {
          if (type == "Commerce") {
            // Filter data where typeId is "2"
            filteredData =
                filteredData.where((element) => element.typeId == "2").toList();
          } else if (type == "Industrie") {
            // Filter data where typeId is "1"
            filteredData =
                filteredData.where((element) => element.typeId == "1").toList();
          } else if (type == "Services") {
            // Filter data where typeId is "3"
            filteredData =
                filteredData.where((element) => element.typeId == "3").toList();
          }

          // Update the entire EnterPriseLegalForm object for mainActivityRes
          for (var e in filteredData) {
            var name =
                state.list![index].formPostData?['detail']['mainActivity'];
            if (name != e.name) {
              data.enterPriseLegalForm!.data?.forEach((element) {
                if (name == element.name) {
                  filteredData = [];
                  filteredData.add(element);
                }
              });
            }
          }
          newMainActivityRes = newMainActivityRes?.copyWith(data: filteredData);
        }
        emit(state.copyWith(
          mainActivityRes: newMainActivityRes,
        ));
      }
    }
    // Emit the updated state with the new EnterPriseLegalForm objects
  }

  void deleteSelectedRows(
      List<int> selectedIndices, int enterPriseIndex, String? fieldName) {
    var formPostData =
        state.list![enterPriseIndex].formPostData?['detail'][fieldName];
    if (formPostData is List && formPostData.isNotEmpty) {
      // Remove the element at index 0
      for (int index in selectedIndices.reversed) {
        formPostData.removeAt(index);
      }
    } else {
      debugPrint("formPostData is either not a List or is empty.");
    }
    state.list![enterPriseIndex].formPostData?['detail'][fieldName!] =
        formPostData;
    emit(state.copyWith(list: state.list));
  }

  void deleteSingleSelectedRows(
      int selectedIndex, int enterPriseIndex, String? fieldName) {
    var formPostData =
        state.list![enterPriseIndex].formPostData?['detail'][fieldName];
    if (formPostData is List && formPostData.isNotEmpty) {
      // Remove the element at index 0

      formPostData.removeAt(selectedIndex);
    } else {
      debugPrint("formPostData is empty.");
    }
    state.list![enterPriseIndex].formPostData?['detail'][fieldName!] =
        formPostData;
    emit(state.copyWith(list: state.list));
  }

  addRow(parentName, enterPriseIndex) {
    // int activityCount = int.tryParse(value) ?? 0; // Safely parse the integer
    if (parentName == "enterprise_secondary_activities") {
      Map<String, String> newRow = {
        "name_of_secondary_activities": "",
        "details_of_secondary_activities": "",
        "is_data_added": "Yes"
      };
      // Ensure "enterprise_secondary_activities" exists as a list, then add newRow
      if (state.list![enterPriseIndex].formPostData?['detail']
              ["enterprise_secondary_activities"] ==
          null) {
        state.list![enterPriseIndex].formPostData?['detail']
            ["enterprise_secondary_activities"] = [newRow];
      } else {
        (state.list![enterPriseIndex].formPostData?['detail']
                ["enterprise_secondary_activities"] as List)
            .add(newRow);
      }

      emit(state.copyWith(list: state.list));
    } else if (parentName == "establishments") {
      Map<String, String> newRow = {
        "name_of_establishment": "",
        "location_of_establishment": "",
        "is_data_added": "Yes"
      };
      if (state.list![enterPriseIndex].formPostData?['detail']
              ["establishments"] ==
          null) {
        state.list![enterPriseIndex].formPostData?['detail']
            ["establishments"] = [newRow];
      } else {
        (state.list![enterPriseIndex].formPostData?['detail']["establishments"]
                as List)
            .add(newRow);
      }

      emit(state.copyWith(list: state.list));
    }

    // Update the corresponding field in formPostData
  }

  Future saveSurvey(CadastralData cadastral, EnterPriseData? enterprise) async {
    final ctx = getCtx(); // Store the context once
    if (ctx == null) return;
    List<ConnectivityResult> connectivityStatus =
        await ConnectivityService().getConnectivityStatus();
    bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
        connectivityStatus.contains(ConnectivityResult.mobile);
    emit(state.copyWith(createSurveyProcessState: ProcessState.loading));
    try {
      // If there's no internet, collect local data to store in DB
      if (!hasInternet) {
        if ((enterprise?.formPostData ?? {}).isNotEmpty &&
            enterprise?.formPostData?['detail']["name_or_business_name"] !=
                null) {
          enterprise?.formPostData?['detail']["latitude"] = cadastral.latitude;
          enterprise?.formPostData?['detail']["longitude"] =
              cadastral.longitude;
          enterprise?.formPostData?['detail']["cadastral_parent"] =
              cadastral.name;

          enterprise?.formPostData?['detail']['share_capital'] =
              enterprise.formPostData?['detail']['share_capital'] != null
                  ? int.tryParse(enterprise.formPostData?['detail']
                                  ['share_capital']
                              .toString()
                              .replaceAll(',', '')
                              .trim() ??
                          "") ??
                      0
                  : null;

          enterprise?.formPostData?['detail']["annual_rental_value"] =
              enterprise.formPostData?['detail']["annual_rental_value"] != null
                  ? int.tryParse(enterprise.formPostData?['detail']
                                  ["annual_rental_value"]
                              .toString()
                              .replaceAll(',', '')
                              .trim() ??
                          "") ??
                      0
                  : 0;
        }

        if (enterprise?.formPostData?['detail']['isModified'] == true) {
          enterprise?.formPostData?['detail']['isPending'] = true;
          await DbHelper().updateEnterprise(
              cadastral.name ?? "", enterprise?.formPostData ?? {});
        } else {
          if (enterprise?.formPostData?['detail']['name'] == null) {
            enterprise?.formPostData?['detail']['isPending'] = true;
            await DbHelper().saveEnterprise(
                cadastral.name ?? "", enterprise?.formPostData ?? {});
          }
        }

        emit(state.copyWith(createSurveyProcessState: ProcessState.done));

        toast(getCtx()!, tr("surveyLocalSuccess"), isError: false);
        return true; // Exit as we don't want to call API without internet
      } else {
        var response;

        // for (EnterPriseData e in state.list?.whereType<EnterPriseData>() ?? []) {
        if ((enterprise?.formPostData?['detail'] ?? {}).isNotEmpty && enterprise?.formPostData?['detail']["name_or_business_name"] != null) {
          // Assign current location
          enterprise?.formPostData?['detail']["latitude"] = cadastral.latitude;
          enterprise?.formPostData?['detail']["longitude"] = cadastral.longitude;
          enterprise?.formPostData?['detail']["cadastral_parent"] = cadastral.name;

          enterprise?.formPostData?['detail']['share_capital'] = enterprise.formPostData?['detail']['share_capital'] != null ? int.tryParse(enterprise.formPostData?['detail']['share_capital'].toString().replaceAll(',', '').trim() ?? "") ?? 0 : null;

          enterprise?.formPostData?['detail']["annual_rental_value"] = enterprise.formPostData?['detail']["annual_rental_value"] != null ? int.tryParse(enterprise.formPostData?['detail']["annual_rental_value"].toString().replaceAll(',', '').trim() ?? "") ?? 0 : 0;
        }

        if (enterprise?.formPostData?['detail']['name'] != null &&
            enterprise?.formPostData?['detail']['isModified'] == true) {
          if (enterprise?.formPostData?['detail']['isPending'] != true) {
            response = await updateEnterprise(enterprise?.formPostData,
                enterprise?.formPostData?['detail']['name'],
                cadName: cadastral.name);
            if (response == null) {
              enterprise?.formPostData?['detail']['unsaved'] = true;
              await DbHelper().storeUnsavedEnterprises(
                  "unsaved",
                  enterprise?.formPostData?['detail']['cadastral_parent'],
                  enterprise?.formPostData ?? {});
              toast(getCtx()!,
                  "${enterprise?.formPostData?['detail']['name_or_business_name']} ${tr("failedToUpdate")}",
                  isError: true);
            } else {
              enterprise?.formPostData?['detail'].remove('unsaved');
              await DbHelper().deleteUnsavedEnterprise(
                  "unsaved",
                  enterprise?.formPostData?['detail']['cadastral_parent'],
                  enterprise?.formPostData?['detail']['name_or_business_name']);
            }
          }
        } else {
          if (enterprise?.formPostData?['detail']['name'] == null) {
            if (enterprise?.formPostData?['detail']['isPending'] != true) {
              response = await ApiHelper().createSurvey(enterprise?.formPostData ?? {});

              if (response == null) {
                print("response wtih null saving in unsaved == $response");
                enterprise?.formPostData?['detail']['unsaved'] = true;
                await DbHelper().storeUnsavedEnterprises(
                    "unsaved",
                    enterprise?.formPostData?['detail']['cadastral_parent'],
                    enterprise?.formPostData ?? {});
                toast(getCtx()!,
                    "${enterprise?.formPostData?['detail']['name_or_business_name']}:${enterprise?.formPostData?['detail']['cadastral_parent']} ${tr("failedToSave")}",
                    isError: true);
              } else {
                enterprise?.formPostData?['detail'].remove('unsaved');
                await DbHelper().deleteUnsavedEnterprise(
                    "unsaved",
                    enterprise?.formPostData?['detail']['cadastral_parent'],
                    enterprise?.formPostData?['detail']
                        ['name_or_business_name']);
              }
            }
          }

          if (response != null) {
            // Process response fields
            for (var e in state.templateData?.data?.docs![0].fields ?? []) {
              if ((e.dependsOn ?? "").contains('eval')) {
                response.remove(e.fieldName); // Remove unnecessary fields
              }
            }
            // Extract name to search
            var targetName = enterprise?.formPostData?['detail']
                    ?['name_or_business_name']
                ?.toString()
                .toLowerCase();

            int existingIndex = state.list!.indexWhere((e) =>
                e.formPostData?['detail']['name_or_business_name']
                    ?.toString()
                    .toLowerCase() ==
                targetName);
            print(existingIndex);
            state.list![existingIndex]?.formPostData?['detail']["name"] =
                response['name'];
            state.list![existingIndex]?.formPostData?['detail']?['name_or_business_name'] = response['name_or_business_name'];
            state.list![existingIndex]?.companyName = response['name_or_business_name'];
            var responseWithImg = await processFilesWithImages(response);

            await DbHelper().saveEnterprise(
              response['cadastral_parent'] ?? "",
              {"doctype": "Enterprise", "detail": responseWithImg},
            );

            state.enterPriseData?.data?.add(EnterPrise.fromJson(response));
          }
        }

        emit(state.copyWith(
            createSurveyProcessState: ProcessState.done,
            list: state.list,
            enterPriseData: state.enterPriseData));

        return response;
      }
    } catch (e) {
      emit(state.copyWith(createSurveyProcessState: ProcessState.error));

      if (ctx != null) {
        debugPrint("createSurvey error: ${e.toString()}");
      }
      return false;
    }
  }

  Future saveIdentitySurvey(
      CadastralData cadastral,  identityEnterprise) async {
    final ctx = getCtx();
    if (ctx == null) return;
    List<ConnectivityResult> connectivityStatus =
        await ConnectivityService().getConnectivityStatus();
    bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
        connectivityStatus.contains(ConnectivityResult.mobile);
    emit(state.copyWith(createSurveyProcessState: ProcessState.loading));
    try {
      // If there's no internet, collect local data to store in DB
      if (!hasInternet) {
        // List<Map<dynamic, dynamic>> localData = [];

        if ((identityEnterprise?.identifyFormPostData ?? {}).isNotEmpty &&
            identityEnterprise?.identifyFormPostData?['detail']
                    ["name_or_trade_name"] !=
                null) {
          identityEnterprise?.identifyFormPostData?['detail']
              ["cadastral_parent"] = cadastral.name;

          // localData.add(e.identifyFormPostData ?? {});
        }

        // Save locally when no internet
        if (identityEnterprise?.identifyFormPostData?['detail']['isModified'] ==
            true) {
          identityEnterprise?.identifyFormPostData?['detail']['isPending'] =
              true;
          await DbHelper().updateIdentityEnterprise(cadastral.name ?? "",
              identityEnterprise?.identifyFormPostData ?? {});
        } else {
          if (identityEnterprise?.identifyFormPostData?['detail']['name'] ==
              null) {
            identityEnterprise?.identifyFormPostData?['detail']['isPending'] =
                true;
            await DbHelper().saveIdentityEnterprise(cadastral.name ?? "",
                identityEnterprise?.identifyFormPostData ?? {});
          }
        }
        // You can now access both `index` and `enterprise` here

        emit(state.copyWith(createSurveyProcessState: ProcessState.done));

        toast(getCtx()!, tr("surveyLocalSuccess"), isError: false);
        return true; // Exit as we don't want to call API without internet
      } else {
        var response;
        EnterPriseIdentificationDetailData? data;
        if ((identityEnterprise?.identifyFormPostData?['detail'] ?? {})
                .isNotEmpty &&
            identityEnterprise?.identifyFormPostData?['detail']
                    ["name_or_trade_name"] !=
                null &&
            identityEnterprise?.identifyFormPostData?['detail']['name'] ==
                null) {
          identityEnterprise?.identifyFormPostData?['detail']
              ["cadastral_parent"] = cadastral.name;
        }

        if (identityEnterprise?.identifyFormPostData?['detail']['name'] ==
            null) {
          response = await ApiHelper()
              .createSurvey(identityEnterprise?.identifyFormPostData ?? {});
          if (response == null) {
            identityEnterprise?.identifyFormPostData?['detail']['unsaved'] =
                true;
            ///CONVERT FROM ENTERPRISE TO IDENTIFICATION TO SHOW FAILED ENTERPRISES IN IDENTIFICATION
            var changedData=convertFromEnterpriseToIdentification(identityEnterprise);
            // identityEnterprise
            // state.list?.removeWhere((item)=>item.companyName==data.companyName);
            // state.list?.add(data);
            await DbHelper().storeUnsavedEnterprises(
                "unsavedIdentity",
                changedData.identifyFormPostData?['detail']
                    ['cadastral_parent'],
                changedData.identifyFormPostData??{});
            toast(getCtx()!,
                "${identityEnterprise?.identifyFormPostData?['detail']['name_or_trade_name']}-${identityEnterprise?.identifyFormPostData?['detail']['cadastral_parent']} ${tr("failedToSave")}",
                isError: true);
          } else {
            identityEnterprise?.identifyFormPostData?['detail']
                .remove('unsaved');
            await DbHelper().deleteUnsavedEnterprise(
                "unsavedIdentity",
                identityEnterprise?.identifyFormPostData?['detail']
                    ['cadastral_parent'],
                identityEnterprise?.identifyFormPostData?['detail']
                    ['name_or_trade_name']);
          }

          if (response != null) {
            // Process response fields
            for (var e
                in state.identificationTemplateData?.data?.docs![0].fields ??
                    []) {
              if ((e.dependsOn ?? "").contains('eval')) {
                response.remove(e.fieldName); // Remove unnecessary fields
              }
            }
            state.list?.removeWhere((item) =>
                item.companyName ==
                response['name_or_trade_name']); // Remove matching record

            if (response.isNotEmpty) {
              state.list?.add((
                companyName: response['name_or_trade_name'],
                formPostData: {"doctype": "Enterprise", "detail": {}},
                identifyFormPostData: {
                  "doctype": "Enterprise Identification",
                  "detail": response
                },
              ));
            }
            var object = {
              "message": [response]
            };
            data = updateData(object);
            print(data);
          }
        }

        emit(state.copyWith(
            createSurveyProcessState: ProcessState.done,
            list: state.list,
            identificationEnterPriseData: data));
        return response;
      }
    } catch (e) {
      emit(state.copyWith(createSurveyProcessState: ProcessState.error));

      if (ctx != null) {
        debugPrint("createSurvey error: ${e.toString()}");
      }
      return false;
    }
  }

  updateData(res) {
    return EnterPriseIdentificationDetailData.fromJson(res);
  }

  Future processFilesWithImages(response) async {
    // Ensure the 'files' field exists and is a list
    if (response["files"] != null && response["files"] is List) {
      // Convert the map to a list of Futures
      List<Future> futures = response["files"].map<Future>((file) async {
        var netImgUrl = file['file_url']; // URL of the image

        if (netImgUrl != null) {
          try {
            // Download image and convert to bytes
            Uint8List imgBytes = await downloadImageAsBytes(netImgUrl);

            // Store the image bytes in the 'file' object
            file['netImg'] = imgBytes; // Store the image bytes as netImg
          } catch (e) {
            print('Error downloading image: $e');
          }
        }
      }).toList();

      // Wait for all the Future operations to complete
      await Future.wait(futures);
    }

    // Return the modified response
    return response;
  }

  void updateAssignedPolygons(Set<Polygon> polygons) {
    final updatedSet = {
      ...(state.polygonsWithAssignedParcels ?? {}),
      ...polygons
    };
    emit(state.copyWith(polygonsWithAssignedParcels: updatedSet));
  }

  updateFormStatus(String? text, key) {
    final updatedSubtitle =
        LinkedHashMap<String, String>.from(state.subtitle ?? {});
    updatedSubtitle[key] = text ?? "";
    emit(state.copyWith(subtitle: updatedSubtitle));
  }

  Future downloadImageAsBytes(String imageUrl) async {
    final response = await http.get(Uri.parse('$baseUrl$imageUrl'));
    print(baseUrl);
    if (response.statusCode == 200) {
      return response.bodyBytes; // Return the image as Uint8List
    } else {
      throw Exception("Failed to load image");
    }
  }

  saveIdentityEnterpriseToServer(cadName, index, data) async {
    try {
      var response = await ApiHelper().createSurvey(data);
      if (response == null) {
        data['detail']['unsaved'] = true;
        await DbHelper().storeUnsavedEnterprises(
            "unsavedIdentity", data['detail']['cadastral_parent'], data);
        DbHelper().deleteIdentityEnterprise(
            cadName, data['detail']['name_or_trade_name']);
        toast(getCtx()!,
            "${data['detail']['name_or_trade_name']}-${data['detail']['cadastral_parent']} ${tr("failedToSave")}",
            isError: true);
      } else {
        data['detail'].remove('unsaved');
        await DbHelper().deleteUnsavedEnterprise(
            "unsavedIdentity",
            data['detail']['cadastral_parent'],
            data['detail']['name_or_trade_name']);
        DbHelper().deleteIdentityEnterprise(
            cadName, data['detail']['name_or_trade_name']);
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: false);
    }
  }

  void updateMarkerProgress(double progress) {
    emit(state.copyWith(startupProgress: progress));
  }

  void showMarkersLoading(MarkerLoading status) {
    emit(state.copyWith(status: status));
  }

  showAllCount(user) async {
    try {
      if (state.connectionStatus == ConnectivityStatus.online) {
        var body = {"user": user};
        var res_1 = await ApiHelper().cadastralConductedVisitedCount(body);

        emit(state.copyWith(
            conductedCadastralsCount: res_1['conducted'],
            cadastralsVisitedCount: res_1['visited']));
      }
    } on ApiFailure catch (e) {
      if (e.code == 401) {
        // Handle 401 (Unauthorized) error and refresh the token
        await getCtx()!.read<AuthCubit>().refreshToken();
        // Retry the data fetching once the token is refreshed
        return await showAllCount(user);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        // Show an error toast for other API failures
        toast(getCtx()!, e.message, isError: true);
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }

  saveEnterpriseToServer(String key, int index, data) async {
    try {
      var response = await ApiHelper().createSurvey(data);
      if (response == null) {
        data['detail']['unsaved'] = true;
        await DbHelper().storeUnsavedEnterprises(
            "unsaved", data['detail']['cadastral_parent'], data);
        toast(getCtx()!,
            "${data['detail']['name_or_business_name']}-${data['detail']['cadastral_parent']} ${tr("failedToSave")}",
            isError: true);
      } else {
        data['detail'].remove('unsaved');
        await DbHelper().deleteUnsavedEnterprise(
            "unsaved",
            data['detail']['cadastral_parent'],
            data['detail']['name_or_business_name']);
      }
      for (var e in state.templateData?.data?.docs![0].fields ?? []) {
        if ((e.dependsOn ?? "").contains('eval')) {
          // Check if response contains the fieldName and remove it
          if (response != null && response is Map) {
            if (response.containsKey(e.fieldName)) {
              response.remove(e.fieldName); // Remove the field by key
            }
          }
        }
      }

      if (response != null) {
        var responseWithImg = await processFilesWithImages(response);
        await DbHelper().updateEnterprise(
            key, {"doctype": "Enterprise", "detail": responseWithImg});
      } else {
        toast(getCtx()!,
            "${data['detail']['name_or_business_name']}-${data['detail']['cadastral_parent']} ${tr("failedToSave")}",
            isError: true);
      }
    } on ApiFailure catch (e) {
      debugPrint("save error ${e.message.toString()}");
      if (e.code == 401) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        saveEnterpriseToServer(key, index, data);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        toast(getCtx()!, e.message, isError: true);
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: false);
    }
  }

  // createSurvey(
  //   CadastralData cadastral,
  //   String? status,
  // ) async {
  //   final ctx = getCtx(); // Store the context once
  //   if (ctx == null) return;
  //   List<ConnectivityResult> connectivityStatus =
  //       await ConnectivityService().getConnectivityStatus();
  //   List<Map<dynamic, dynamic>> localData = [];
  //   bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
  //       connectivityStatus.contains(ConnectivityResult.mobile);
  //   emit(state.copyWith(createSurveyProcessState: ProcessState.loading));
  //   try {
  //     // If there's no internet, collect local data to store in DB
  //     if (!hasInternet) {
  //       for (EnterPriseData e in state.list ?? []) {
  //         if ((e.formPostData ?? {}).isNotEmpty) {
  //           e.formPostData?['detail']["latitude"] = cadastral.latitude;
  //           e.formPostData?['detail']["longitude"] = cadastral.longitude;
  //           e.formPostData?['detail']["cadastral_parent"] = cadastral.name;
  //
  //           e.formPostData?['detail']['share_capital'] =
  //               e.formPostData?['detail']['share_capital'] != null
  //                   ? int.tryParse(e.formPostData?['detail']['share_capital']
  //                           .toString()
  //                           .replaceAll(',', '')
  //                           .trim()??"") ??
  //                       0
  //                   : null;
  //
  //           e.formPostData?['detail']["annual_rental_value"] =
  //               e.formPostData?['detail']["annual_rental_value"] != null
  //                   ? int.tryParse(e.formPostData?['detail']["annual_rental_value"]
  //                           .toString()
  //                           .replaceAll(',', '')
  //                           .trim()??'') ??
  //                       0
  //                   : null;
  //
  //           var enterpriseData =
  //               await DbHelper().getEnterprise(cadastral.name ?? "");
  //           print(enterpriseData);
  //           // if(enterpriseData.length==0){
  //           //   localData.add(e.formPostData ?? {});
  //           // }
  //           // else{
  //           //   for (var el in enterpriseData) {
  //           //     if (el['detail']['name_or_business_name']?.toLowerCase() !=
  //           //         e.companyName?.toLowerCase()) {
  //           //       localData.add(e.formPostData ?? {});
  //           //     }
  //           //   }
  //           // }
  //
  //         }
  //       }
  //
  //       // Save locally when no internet
  //       await DbHelper()
  //           .saveSurveyData(localData, status, cadastral.name ?? "");
  //       emit(state.copyWith(createSurveyProcessState: ProcessState.done));
  //
  //       toast(getCtx()!, tr("surveyLocalSuccess"), isError: false);
  //       return true; // Exit as we don't want to call API without internet
  //     } else {
  //       // If there's internet, attempt to create survey
  //       for (EnterPriseData e in state.list ?? []) {
  //         if ((e.formPostData ?? {}).isNotEmpty) {
  //           // Assign current location
  //           e.formPostData?['detail']["latitude"] = cadastral.latitude;
  //           e.formPostData?['detail']["longitude"] = cadastral.longitude;
  //           e.formPostData?['detail']["cadastral_parent"] = cadastral.name;
  //
  //           e.formPostData?['detail']['share_capital'] =
  //               e.formPostData?['detail']['share_capital'] != null
  //                   ? int.tryParse(e.formPostData?['detail']['share_capital']
  //                           .toString()
  //                           .replaceAll(',', '')
  //                           .trim()??"") ??
  //                       0
  //                   : null;
  //
  //           e.formPostData?['detail']["annual_rental_value"] =
  //               e.formPostData?['detail']["annual_rental_value"] != null
  //                   ? int.tryParse(e.formPostData?['detail']["annual_rental_value"]
  //                           .toString()
  //                           .replaceAll(',', '')
  //                           .trim()??"") ??
  //                       0
  //                   : null;
  //
  //           localData.add(e.formPostData ?? {});
  //         }
  //       }
  //       // Upload the data to the API
  //       if (localData.isNotEmpty) {
  //         var res = await uploadSurveyDataToServer(
  //             localData, cadastral.name ?? "", status);
  //         emit(state.copyWith(createSurveyProcessState: ProcessState.done));
  //         return res;
  //       }
  //     }
  //   } catch (e) {
  //     emit(state.copyWith(createSurveyProcessState: ProcessState.error));
  //
  //     if (ctx != null) {
  //       debugPrint("createSurvey error: ${e.toString()}");
  //     }
  //     return false;
  //   }
  // }
  // uploadSurveyDataToServer(
  //     List<Map<dynamic, dynamic>> localData, String cadName, String? status,
  //     {bool isToastNeed = true, int? removeIndex}) async {
  //   try {
  //     // If we have internet, upload data to the API
  //     var response;
  //     var allRes=[];
  //     for (Map<dynamic, dynamic> data in localData) {
  //
  //       if (data['detail']['name'] != null) {
  //         if (data['detail']['isModified'] == true) {
  //           response=await updateEnterprise(data, data['detail']['name']);
  //           if(response==null){
  //             toast(getCtx()!,"${data['detail']['name_or_business_name']} ${tr("failedToUpdate")}",isError: true);
  //           }
  //           allRes.add(response);
  //         } else {
  //           response = EnterPrise();
  //           // toast(getCtx()!, "${data['detail']['name_or_business_name']} ${tr("noModifiedData")}");
  //         }
  //       } else {
  //         if(data['detail']['name']==null) {
  //           response = await ApiHelper().createSurvey(data);
  //
  //           if (response == null) {
  //             toast(getCtx()!,
  //                 "${data['detail']['name_or_business_name']} ${tr("failedToSave")}",
  //                 isError: true);
  //           }
  //           allRes.add(response);
  //         }
  //       }
  //     }
  //     if( allRes.any((e) => e == null)){
  //       return null;
  //     }
  //
  //     if (status != null ) {
  //       await createCadPlot(cadName: cadName, status: status);
  //       if (removeIndex != null) {
  //         await DbHelper().deleteSurveyData(removeIndex);
  //       }
  //       await DbHelper().deleteEnterprise(cadName);
  //       emit(state.copyWith(list: []));
  //       await getCadastralSurveyData();
  //
  //       if (isToastNeed) {
  //         toast(getCtx()!, tr("surveyCreatedSuccessfully"), isError: false);
  //       }
  //       return true;
  //     } else {
  //       // If we were offline, just notify that data is saved and exit
  //       toast(getCtx()!, tr('surveyLocalSuccess'), isError: false);
  //       return false;
  //     }
  //   } on ApiFailure catch (e) {
  //     debugPrint("uploadFile error ${e.message.toString()}");
  //     if (e.code == 401) {
  //       await getCtx()!.read<AuthCubit>().refreshToken();
  //       uploadSurveyDataToServer(localData, cadName, status);
  //     }
  //     else if(e.code == 403){
  //       toast(getCtx()!,tr("unauthorized"),isError: false);
  //       debugPrint("User do not have permission to access this api");
  //     }
  //     else {
  //       const errorIndicator = "InvalidPhoneNumberError:";
  //
  //       // Check if the error contains the indicator phrase
  //       if (e.message.contains(errorIndicator)) {
  //         // Extract the substring after "InvalidPhoneNumberError:"
  //         final displayedError =
  //         cleanErrorMessage(e.message.split(errorIndicator).last.trim());
  //         toast(getCtx()!, displayedError.toString(), isError: true);
  //       } else {
  //         toast(getCtx()!, e.message.toString(), isError: true);
  //       }
  //       return false;
  //     }
  //   } catch (e) {
  //     toast(getCtx()!, e.toString(), isError: false);
  //     // Handle any upload failure
  //     debugPrint("Error uploading survey data: $e");
  //     return false;
  //   }
  // }

  updateIdentityEnterprise(data, name, {String? cadName, int? index}) async {
    data['name'] = name;
    var response = await ApiHelper().updateSurvey(data);
    // if (response == null) {
    //   data['detail']['unsaved']=true;
    //   await DbHelper().storeUnsavedEnterprises(data['detail']['cadastral_parent'],data);
    //   toast(getCtx()!,
    //       "${data['detail']['name_or_business_name']} ${tr(
    //           "failedToSave")}", isError: true);
    // }
    // else{
    //   data['detail'].remove('unsaved');
    //   await DbHelper().deleteUnsavedEnterprise(data['detail']['cadastral_parent'],data['detail']['name_or_business_name']);
    //
    // }
    for (var e
        in state.identificationTemplateData?.data?.docs![0].fields ?? []) {
      if ((e.dependsOn ?? "").contains('eval')) {
        // Check if response contains the fieldName and remove it
        if (response != null && response is Map) {
          if (response.containsKey(e.fieldName)) {
            response.remove(e.fieldName); // Remove the field by key
          }
        }
      }
    }

    // if (response != null && index != null) {
    //   data['detail']['isModified']=false;
    //   data.remove('name');
    //   var responseWithImg=await processFilesWithImages(response);
    //   await DbHelper().updateEnterprise(cadName ?? "", index, {"doctype":"Enterprise","detail":responseWithImg});
    // }

    return response;
  }

  updateEnterprise(data, name, {String? cadName}) async {
    data['name'] = name;
    var response = await ApiHelper().updateSurvey(data);
    if (response == null) {
      data['detail']['unsaved'] = true;
      await DbHelper().storeUnsavedEnterprises(
          "unsaved", data['detail']['cadastral_parent'], data);
      toast(getCtx()!,
          "${data['detail']['name_or_business_name']}-${data['detail']['cadastral_parent']} ${tr("failedToSave")}",
          isError: true);
    } else {
      data['detail'].remove('unsaved');
      await DbHelper().deleteUnsavedEnterprise(
          "unsaved",
          data['detail']['cadastral_parent'],
          data['detail']['name_or_business_name']);
    }
    for (var e in state.templateData?.data?.docs![0].fields ?? []) {
      if ((e.dependsOn ?? "").contains('eval')) {
        // Check if response contains the fieldName and remove it
        if (response != null && response is Map) {
          if (response.containsKey(e.fieldName)) {
            response.remove(e.fieldName); // Remove the field by key
          }
        }
      }
    }

    if (response != null) {
      data['detail']['isModified'] = false;
      data.remove('name');
      var responseWithImg = await processFilesWithImages(response);
      await DbHelper().updateEnterprise(
          cadName ?? "", {"doctype": "Enterprise", "detail": responseWithImg});
    }

    return response;
  }

  changeCurrentLocation(Stream<Position> currentLoc) {
    emit(state.copyWith(currentPosition: currentLoc));
  }

  void setExpandedIndex(int? index) {
    emit(state.copyWith(expandedIndex: index));
  }

  // Future<void> createCadPlot({String? cadName, String? status}) async {
  //   final ctx = getCtx();
  //   try {
  //     // Store the context once
  //     if (ctx == null) return;
  //     var body = {
  //       "status": status,
  //     };
  //
  //     await ApiHelper().updateCadPlot(body, cadName ?? "");
  //   } on ApiFailure catch (e) {
  //     debugPrint("createSurvey error: ${e.message}");
  //
  //     if (e.code == 401) {
  //       // Token refresh logic
  //       await ctx?.read<AuthCubit>().refreshToken();
  //       await createCadPlot(
  //           cadName: cadName,
  //           status: status); // Reattempt after refreshing token
  //       return; // Avoid proceeding further after retry
  //     }
  //     else if(e.code == 403){
  //       toast(getCtx()!,tr("unauthorized"),isError: false);
  //       debugPrint("User do not have permission to access this api");
  //     }
  //     else {
  //       toast(getCtx()!, e.message.toString(), isError: true);
  //       return; // Exit on error
  //     }
  //   } catch (e) {
  //     final ctx = getCtx();
  //     if (ctx != null) {
  //       toast(getCtx()!, e.toString(), isError: true);
  //     }
  //   }
  // }

  Future<void> createGeoCadPlot(String user,List<Role> roles,{GeoSpatialData? data, lat, long}) async {
    final ctx = getCtx();
    try {
      // Store the context once
      if (ctx == null) return null;
      var body = {
        "section": data?.message?.section ?? "",
        "ilots": data?.message?.ilots,
        "lots": data?.message?.lots,
        "municipality": data?.message?.municipality,
        "cadastral_parcel": data?.message?.cadastralParcel,
        "cadastral_parcel_address": data?.message?.address,
        "region": data?.message?.region,
        "latitude": lat,
        "longitude": long,
        "said":data?.message?.said,
        "status": "Visitée",
        "survey":
            "{\"type\":\"FeatureCollection\",\"features\":[{\"type\":\"Feature\",\"properties\":{},\"geometry\":{\"type\":\"Point\",\"coordinates\":[$long,$lat]}}]}"
      };

      if(user!="admin@example.com"){

        if(roles.any((r)=>r.role=="Investigator") ){
          body["investigators"]= [ {
            "doctype": "Cadastral Emails",
            "email": user
          }];
        }
        if(roles.any((r)=>r.role=="SurveyAdmin")){
          body["said_chiefs"]=[{
            "doctype": "Cadastral Emails",
            "email": user
          }];
        }

      }

      var res = await ApiHelper().createCadPlot(body);
      emit(state.copyWith(cadastralData: res));
    } on ApiFailure catch (e) {
      debugPrint("createSurvey error: ${e.message}");

      if (e.code == 401) {
        await ctx?.read<AuthCubit>().refreshToken();
        await createGeoCadPlot(user,roles,data: data);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      } else {
        var cleanMsg = e.message.replaceAll("frappe.exceptions.ValidationError: ", "");
        toast(getCtx()!, cleanMsg, isError: true);
      }
    } catch (e) {
      final ctx = getCtx();
      if (ctx != null) {
        toast(getCtx()!, e.toString(), isError: true);
      }
    }
    // return null;
  }

  /// Splits a cadastral parcel into the specified number of sub-parcels
  /// and saves them to local Hive storage
  Future<List<CadastralData>> splitCadastralParcel({
    required CadastralData parentParcel,
    required int numberOfSplits,
  }) async {
    if (numberOfSplits < 2) {
      toast(getCtx()!, tr("minimumSplitNumber"), isError: true);
      return [];
    }

    try {
      List<CadastralData> splitParcels = [];
      final now = DateTime.now().toIso8601String();

      // Get total enterprise counts from parent
      int totalEnterpriseCount = parentParcel.enterpriseCount ?? 0;
      int totalIdentificationCount = parentParcel.enterpriseIdentificationCount ?? 0;
      int totalEnterprises = totalEnterpriseCount + totalIdentificationCount;

      // Distribute enterprises among splits
      // Example: 4 enterprises split into 2 = 2 each
      // Example: 3 enterprises split into 2 = 2 and 1
      // Example: 5 enterprises split into 2 = 3 and 2 (first gets extra)
      List<int> enterpriseDistribution = _distributeEnterprisesAmongSplits(totalEnterpriseCount, numberOfSplits);
      List<int> identificationDistribution = _distributeEnterprisesAmongSplits(totalIdentificationCount, numberOfSplits);

      for (int i = 1; i <= numberOfSplits; i++) {
        // Create a new cadastral parcel for each split
        final splitParcel = CadastralData(
          name: "${parentParcel.name}_SPLIT_$i",
          owner: parentParcel.owner,
          creation: now,
          modified: now,
          modifiedBy: getCtx()?.read<AuthCubit>().state.userData?.data?.email,
          docstatus: 0,
          idx: i,
          section: parentParcel.section,
          said: parentParcel.said,
          ilots: parentParcel.ilots,
          lots: parentParcel.lots,
          cadastralParcel: "${parentParcel.cadastralParcel}-$i",
          cadastralParcelAddress: parentParcel.cadastralParcelAddress,
          user: getCtx()?.read<AuthCubit>().state.userData?.data?.email,
          latitude: parentParcel.latitude,
          longitude: parentParcel.longitude,
          createdDatetime: now,
          status: "Draft",
          survey: parentParcel.survey,
          region: parentParcel.region,
          municipality: parentParcel.municipality,
          details: "Split $i of ${parentParcel.cadastralParcel}",
          isAbsenceOfEconomicActivity: null,
          cadastralParcelNumber: "${parentParcel.cadastralParcelNumber}-$i",
          enterpriseCount: enterpriseDistribution[i - 1],
          enterpriseIdentificationCount: identificationDistribution[i - 1],
        );

        splitParcels.add(splitParcel);
      }

      // Save to local Hive storage
      await DbHelper().saveSplitParcels(parentParcel.name ?? "", splitParcels);

      toast(getCtx()!, "${tr("parcelSplitSuccess")} $numberOfSplits", isError: false);

      return splitParcels;
    } catch (e) {
      debugPrint("Error splitting parcel: $e");
      toast(getCtx()!, tr("parcelSplitError"), isError: true);
      return [];
    }
  }

  /// Distribute enterprises among split parcels
  /// Example: 4 enterprises split into 2 = [2, 2]
  /// Example: 3 enterprises split into 2 = [2, 1]
  /// Example: 5 enterprises split into 3 = [2, 2, 1]
  /// Example: 5 enterprises split into 2 = [3, 2]
  List<int> _distributeEnterprisesAmongSplits(int totalEnterprises, int numberOfSplits) {
    List<int> distribution = List.filled(numberOfSplits, 0);

    if (totalEnterprises <= 0) {
      return distribution;
    }

    // Calculate base amount each split gets
    int baseAmount = totalEnterprises ~/ numberOfSplits;
    int remainder = totalEnterprises % numberOfSplits;

    for (int i = 0; i < numberOfSplits; i++) {
      distribution[i] = baseAmount;
      // Distribute remainder to first splits (so first ones get extra)
      if (i < remainder) {
        distribution[i]++;
      }
    }

    return distribution;
  }

  /// Get all split parcels for a parent parcel from local storage
  Future<List<CadastralData>> getSplitParcelsForParent(String parentParcelName) async {
    return await DbHelper().getSplitParcels(parentParcelName);
  }

  /// Delete split parcels for a parent parcel
  Future<void> deleteSplitParcels(String parentParcelName) async {
    await DbHelper().deleteSplitParcels(parentParcelName);
    await DbHelper().deleteSplitLines(parentParcelName);
    await DbHelper().deleteSplitPolygons(parentParcelName);
  }

  /// Save split polygons for a parcel
  Future<void> saveSplitPolygons(String parentParcelName, List<Polygon> polygons) async {
    // Convert Polygon to Map for storage
    List<Map<String, dynamic>> polygonsData = polygons.map((polygon) {
      return {
        'points': polygon.points.map((point) => {
          'lat': point.latitude,
          'lng': point.longitude,
        }).toList(),
        'label': polygon.label,
        'color': polygon.color?.value,
        'borderColor': polygon.borderColor.value,
        'borderStrokeWidth': polygon.borderStrokeWidth,
      };
    }).toList();

    await DbHelper().saveSplitPolygons(parentParcelName, polygonsData);
  }

  /// Get split polygons for a parcel
  Future<List<Polygon>> getSplitPolygons(String parentParcelName) async {
    List<Map<String, dynamic>> polygonsData = await DbHelper().getSplitPolygons(parentParcelName);

    return polygonsData.map((data) {
      List<LatLng> points = (data['points'] as List).map((point) {
        return LatLng(point['lat'], point['lng']);
      }).toList();

      return Polygon(
        points: points,
        label: data['label'],
        color: data['color'] != null ? Color(data['color']) : Colors.green.withValues(alpha: 0.5),
        borderColor: data['borderColor'] != null ? Color(data['borderColor']) : Colors.black,
        borderStrokeWidth: (data['borderStrokeWidth'] as num?)?.toDouble() ?? 2.0,
      );
    }).toList();
  }
}

enum ProcessState {
  none,
  loading,
  done,
  error,
}

extension SurveyTypeExt on SurveyType {
  String get label {
    switch (this) {
      case SurveyType.control:
        return tr('businessControlSurvey');
      case SurveyType.identification:
        return  tr('businessIdentificationSurvey');
      case SurveyType.absenceOfActivity:
        return  tr('absenceOfEconomicActivity');
    }
  }
}

enum SurveyType{
  absenceOfActivity,
  identification,
  control
}

enum ConnectivityStatus { online, offline }

enum MarkerLoading { loading, done, none }

class SurveyState {
  final double startupProgress;
  int? conductedCadastralsCount;
  String? selectedSortOption;
  String? selectedSurveyStatus;
  RTree<CadastralData>spatialTree;
  AbsentOfActivity? absentOfActivity;
  bool? isVisited;
  int? expandedIndex;
  int? cadastralsVisitedCount;
  int? allCadastralsCount;
  int? seenCadastralsCount;
  int? unseenCadastralsCount;
  List<LatLng>? enterprisePoints;
  Set<Polygon>? polygonsWithAssignedParcels;
  int? selectedForm;
  int? toVisitCount;
  int? visitedCount;
  int? cpTotalCount;
  LinkedHashMap<String, dynamic>? subtitle;
  Map<String, dynamic>? regionCounts;
  bool isTokenValid = false;
  bool? filterOn;
  List? municipalitiesRegions;
  List? saidFilterOptions;
  List? saidList;
  List? parcelNumbers;
  List<PlatformFile>? userCameraData;
  List<PlatformFile>? identityUserCameraData;
  List? currentFilter=[];
  SurveyType? selectedSurveyType;
  LatLng? currentLocation;
  List<dynamic>? list = [];
  ProcessState? cadState;
  ProcessState? cadState1;
  ProcessState? enterPriseLoadingState;
  ProcessState? getTemplateProcessState;
  ProcessState? createSurveyProcessState;
  Template? templateData;
  IdentityTemplate? identificationTemplateData;
  GeoSpatialData? geoSpatialData;
  CadestralSurveyData? cadastralParcel;
  CadestralSurveyData? mapCadastralParcel;
  EnterpriseMapData? mapEnterpriseData;
  EnterpriseMapData? cadastralMapEnterpriseData;
  CadastralData? cadastralData;
  CadastralData? markerCadastralDetails;
  CadastralCadPlot? cadastralCadPlot;
  CadestralSurveyData? completedCadastralParcel;
  EnterPriseDetailData? enterPriseData;
  EnterPriseIdentificationDetailData? identificationEnterPriseData;
  Placemark? getCurrentAddress = const Placemark();
  GetAllSurveyModel? getAllSurveyModel;
  Stream<Position>? currentPosition;
  EnterPriseLegalForm? dataRes;
  EnterPriseLegalForm? mainActivityRes;
  int? cadCount;
  List<Polygon> geoPolygons = [];
  ConnectivityStatus? connectionStatus;
  MarkerLoading? status;
  Map<String,dynamic>? userSections;
  Map? reportData;
  RouteResponse? routesResponses;
  String? lastPolygonsUpdatedTime;
  List<Polygon> sectionLayerPolygons=[];
  ProcessState? createAbsentOfActivityState;

  SurveyState(
      {this.list,
         required this.sectionLayerPolygons,
      this.startupProgress = 0.0,
        this.toVisitCount,
        this.visitedCount,
        this.cpTotalCount,
      this.polygonsWithAssignedParcels,
      this.markerCadastralDetails,
        this.userSections,
      this.expandedIndex,
        this.absentOfActivity,
        this.lastPolygonsUpdatedTime,
      this.enterprisePoints,
        this.selectedSortOption,
      this.unseenCadastralsCount,
       required this.spatialTree,
      this.seenCadastralsCount,
      this.conductedCadastralsCount,
        this.saidList,
      this.cadastralsVisitedCount,
      this.allCadastralsCount,
      this.selectedForm,
      this.subtitle,
        this.selectedSurveyStatus,
      this.reportData,
      this.regionCounts,
      this.mapEnterpriseData,
      this.mapCadastralParcel,
      this.parcelNumbers,
      this.isTokenValid = false,
      this.filterOn,
      this.cadastralMapEnterpriseData,
      this.userCameraData,
        this.saidFilterOptions,
      this.municipalitiesRegions,
      this.identityUserCameraData,
      this.currentFilter,
        this.selectedSurveyType,
      this.cadState = ProcessState.none,
      this.cadState1 = ProcessState.none,
      this.geoPolygons = const [],
      this.enterPriseLoadingState = ProcessState.none,
      this.getTemplateProcessState = ProcessState.none,
      this.createSurveyProcessState = ProcessState.none,
        this.createAbsentOfActivityState=ProcessState.none,
      this.currentLocation,
      this.identificationTemplateData,
      this.cadastralData,
      this.cadastralParcel,
      this.templateData,
      this.enterPriseData,
      this.identificationEnterPriseData,
      this.completedCadastralParcel,
      this.geoSpatialData,
      this.cadastralCadPlot,
      this.getAllSurveyModel,
      this.currentPosition,
      this.getCurrentAddress,
      this.dataRes,
      this.mainActivityRes,
      this.connectionStatus,
      this.isVisited,
      this.status,
        this.routesResponses,
      this.cadCount});

  SurveyState copyWith(
          {List<dynamic>? list,
          bool? filterOn,
            List? saidList,
            AbsentOfActivity? absentOfActivity,
          double? startupProgress,
            Map<String,dynamic>? userSections,
          bool? isVisited,
            String? selectedSortOption,
          Set<Polygon>? polygonsWithAssignedParcels,
          List<LatLng>? enterprisePoints,
            String? lastPolygonsUpdatedTime,
          Map? reportData,
          String? selectedSurveyStatus,
          CadastralData? markerCadastralDetails,
          int? conductedCadastralsCount,
          int? expandedIndex,
             RTree<CadastralData>? spatialTree,
            int? cadastralsVisitedCount,
          int? allCadastralsCount,
          int? seenCadastralsCount,
          int? unseenCadastralsCount,  int? toVisitCount,
          int? visitedCount,
          int? cpTotalCount,
          List<PlatformFile>? userCameraData,
          bool isTokenValid = false,
          List? municipalitiesRegions,
            List? saidFilterOptions,
          Map<String, dynamic>? regionCounts,
          int? selectedForm,
          List<Polygon>? geoPolygons,
          EnterpriseMapData? mapEnterpriseData,
          // EnterpriseMapData? mapEnterpriseIdentificationData,
          EnterpriseMapData? cadastralMapEnterpriseData,
          List? currentFilter,
            SurveyType? selectedSurveyType,
          List? parcelNumbers,
          int? cadCount,
          List<PlatformFile>? identityUserCameraData,
          LatLng? currentLocation,
          LinkedHashMap<String, dynamic>? subtitle,
          ProcessState? cadState,
          ProcessState? cadState1,
          IdentityTemplate? identificationTemplateData,
          Template? templateData,
          EnterPriseLegalForm? dataRes,
          EnterPriseLegalForm? mainActivityRes,
          GeoSpatialData? geoSpatialData,
          CadestralSurveyData? cadastralParcel,
          CadestralSurveyData? mapCadastralParcel,
          CadastralData? cadastralData,
          CadastralCadPlot? cadastralCadPlot,
          CadestralSurveyData? completedCadastralParcel,
          EnterPriseDetailData? enterPriseData,
          EnterPriseIdentificationDetailData? identificationEnterPriseData,
          Placemark? getCurrentAddress = const Placemark(),
          GetAllSurveyModel? getAllSurveyModel,
          ProcessState? enterPriseLoadingState,
          Stream<Position>? currentPosition,
          ProcessState? getTemplateProcessState,
          ConnectivityStatus? connectionStatus,
          ProcessState? createAbsentOfActivityState,
          MarkerLoading? status,
            RouteResponse? routesResponses,
              List<Polygon>? sectionLayerPolygons,
          ProcessState? createSurveyProcessState}) =>
      SurveyState(
        list: list ?? this.list,
        spatialTree: spatialTree ?? this.spatialTree,
        seenCadastralsCount: seenCadastralsCount ?? this.seenCadastralsCount,
        absentOfActivity: absentOfActivity ?? this.absentOfActivity,
        selectedSortOption: selectedSortOption ?? this.selectedSortOption,
        selectedSurveyStatus: selectedSurveyStatus ?? this.selectedSurveyStatus,
        markerCadastralDetails:
            markerCadastralDetails ?? this.markerCadastralDetails,
        userSections: userSections??this.userSections,
        unseenCadastralsCount:
            unseenCadastralsCount ?? this.unseenCadastralsCount,
        cadastralsVisitedCount:
            cadastralsVisitedCount ?? this.cadastralsVisitedCount,
        allCadastralsCount: allCadastralsCount ?? this.allCadastralsCount,
        conductedCadastralsCount:
            conductedCadastralsCount ?? this.conductedCadastralsCount,
        lastPolygonsUpdatedTime: lastPolygonsUpdatedTime ?? this.lastPolygonsUpdatedTime,
        routesResponses: routesResponses?? this.routesResponses,
        startupProgress: startupProgress ?? this.startupProgress,
        expandedIndex: expandedIndex ?? this.expandedIndex,
        status: status ?? this.status,
        subtitle: subtitle ?? this.subtitle,
        isVisited: isVisited ?? this.isVisited,
        regionCounts: regionCounts ?? this.regionCounts,
        polygonsWithAssignedParcels:
            polygonsWithAssignedParcels ?? this.polygonsWithAssignedParcels,
        mapEnterpriseData: mapEnterpriseData ?? this.mapEnterpriseData,
        enterprisePoints: enterprisePoints ?? this.enterprisePoints,
        cadastralMapEnterpriseData:
            cadastralMapEnterpriseData ?? this.cadastralMapEnterpriseData,
        selectedForm: selectedForm ?? this.selectedForm,
        reportData: reportData ?? this.reportData,
        isTokenValid: isTokenValid,
        identificationEnterPriseData:
            identificationEnterPriseData ?? this.identificationEnterPriseData,
        identificationTemplateData:
            identificationTemplateData ?? this.identificationTemplateData,
        connectionStatus: connectionStatus ?? this.connectionStatus,
        parcelNumbers: parcelNumbers ?? this.parcelNumbers,
        userCameraData: userCameraData ?? this.userCameraData,
        municipalitiesRegions:
            municipalitiesRegions ?? this.municipalitiesRegions,
        saidFilterOptions: saidFilterOptions ?? this.saidFilterOptions,
        saidList: saidList ?? this.saidList,
        filterOn: filterOn ?? this.filterOn,
        identityUserCameraData:
            identityUserCameraData ?? this.identityUserCameraData,
        currentFilter: currentFilter ?? this.currentFilter,
        selectedSurveyType: selectedSurveyType ?? this.selectedSurveyType,
        geoPolygons: geoPolygons ?? this.geoPolygons,
        cadCount: cadCount ?? this.cadCount,
        dataRes: dataRes ?? this.dataRes,
        mainActivityRes: mainActivityRes ?? this.mainActivityRes,
        currentLocation: currentLocation ?? this.currentLocation,
        cadState: cadState ?? this.cadState,
        cadState1: cadState1 ?? this.cadState1,
        templateData: templateData ?? this.templateData,
        geoSpatialData: geoSpatialData ?? this.geoSpatialData,
        cadastralCadPlot: cadastralCadPlot ?? this.cadastralCadPlot,
        cadastralData: cadastralData ?? this.cadastralData,
        cadastralParcel: cadastralParcel ?? this.cadastralParcel,
        mapCadastralParcel: mapCadastralParcel ?? this.mapCadastralParcel,
        completedCadastralParcel:
            completedCadastralParcel ?? this.completedCadastralParcel,
        enterPriseData: enterPriseData ?? this.enterPriseData,
        getCurrentAddress: getCurrentAddress ?? this.getCurrentAddress,
        getAllSurveyModel: getAllSurveyModel ?? this.getAllSurveyModel,
        enterPriseLoadingState:
            enterPriseLoadingState ?? this.enterPriseLoadingState,
        currentPosition: currentPosition ?? this.currentPosition,
        getTemplateProcessState:
            getTemplateProcessState ?? this.getTemplateProcessState,
        sectionLayerPolygons: sectionLayerPolygons?? this.sectionLayerPolygons,
        createSurveyProcessState:
            createSurveyProcessState ?? this.createSurveyProcessState,
          createAbsentOfActivityState: createAbsentOfActivityState ?? this.createAbsentOfActivityState,
          toVisitCount: toVisitCount ?? this.toVisitCount,
          visitedCount: visitedCount ?? this.visitedCount,
          cpTotalCount: cpTotalCount ?? this.cpTotalCount
      );
}
