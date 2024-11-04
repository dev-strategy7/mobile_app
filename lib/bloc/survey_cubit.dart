import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/helper/api_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/map_helper.dart';
import 'package:survey_app/model/cadastral_cad_plot_model.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/enterprise_data_model.dart';
import 'package:survey_app/model/enterprise_legal_form_model.dart';
import 'package:survey_app/model/geo_spatial_data.dart';
import 'package:survey_app/model/get_all_form_data.dart';
import 'package:survey_app/model/template_model.dart';

class SurveyCubit extends Cubit<SurveyState> {
  SurveyCubit() : super(SurveyState());

  addEnterPrise() {
    try {
      state.list?.add(EnterPriseData(
          companyName: "${tr("enterprise")} ${(state.list?.length ?? 0) + 1}",
          formPostData: {}));
      emit(state.copyWith(list: state.list));
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }

  addInEnterpriseName(index) {
    state.list![index].formPostData?.forEach((e, _) {
      if (e.contains("name_or_business_name")) {
        state.list![index].companyName =
            state.list![index].formPostData!["name_or_business_name"];
      }
    });
    emit(state.copyWith(list: state.list));
  }

  getCurrentLocation() async {
    var currentPosition = await MapHelper().getCurrentLocation();
    state.currentLocation = currentPosition;
    state.getCurrentAddress = (await MapHelper().getAddressFromLatLng(
        state.currentLocation?.latitude ?? 0,
        state.currentLocation?.longitude ?? 0));
    emit(state.copyWith(
        currentLocation: state.currentLocation,
        getCurrentAddress: state.getCurrentAddress));
  }

  // Method to update the data of a specific ent object
  void updateSurveyData(int index, String key, dynamic value,
      {bool? isUpdateUI = false}) {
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
      state.list![index].formPostData![key] = value;
      state.list![index].formPostData!["enterprise_secondary_activities"] = newActivities;
       isUpdateUI=true;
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
      state.list![index].formPostData![key] = value;
      state.list![index].formPostData!["establishments"] = newActivities;
    } else {
      state.list![index].formPostData![key] = value;
    }

    // Emit the updated state if required
    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  void updateEstablishments(int index, String parentKey, int tableCountIndex,
      String key, dynamic value,
      {bool? isUpdateUI = false}) {
    // Check if the key is for secondary activities or establishments
    if ((state.list ?? []).isNotEmpty) {
      state.list![index].formPostData![parentKey][tableCountIndex][key] = value;
    }

    // Emit updated state if required
    if (isUpdateUI == true) {
      emit(state.copyWith(list: state.list));
    }
  }

  setMandatoryField(String fieldName, bool isRequired) {
    state.templateData?.data?.docs![0].fields?.forEach((element) {
      if (element.fieldName == fieldName) {
        element.required = isRequired ? 1 : 0;
      }
    });
    emit(state.copyWith(templateData: state.templateData));
  }

  emptySurveyData(index) {
    if ((state.list ?? []).isNotEmpty) {
      state.list![index].formPostData!.clear();
      emit(state.copyWith(list: state.list));
    }
  }

  emptyData() {
    state.list = [];
    emit(state.copyWith(list: state.list));
  }

  Future<GeoSpatialData?> getGeoSpatialData(body) async {
    try {
      var long = body["long"];
      var lat = body["lat"];
      var res = await ApiHelper().geoMapSpatialData(body);

      if (res != null) {
        if (res.message?.cadastralParcel?.isNotEmpty ?? false) {
          await createGeoCadPlot(data: res, lat: lat, long: long);
        }
      }
      return res;
    } on ApiFailure catch (e) {
      debugPrint("getGeoSpatialData error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCtx();
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("getGeoSpatialData ${error.toString()}");
    }
  }

  Future<CadestralSurveyData?> getCadastralSurveyData({String? filter}) async {
    try {
      emit(state.copyWith(cadState: ProcessState.loading));
      String? filters;
      Map<String, String>? queryParameters;

      if (filter != null) {
        // filters='&filters=[["status", "in", [$filter]]]';
      }
      var countRes = await ApiHelper().getCount();

      // Set up the filters based on the status
      final filterValue = jsonEncode([
        ['status', 'in', ['todo', 'completed']]
      ]);

// Define the query parameters, including filters
      queryParameters = {
        'fields': jsonEncode(['*']),
        'limit_page_length': countRes.toString(),
        'order_by': 'creation desc',
    // Add the filters to query parameters
      };

      var res = await ApiHelper().getSurveyData(queryParameters);
      emit(state.copyWith(cadState: ProcessState.done, cadastralParcel: res));
    } on ApiFailure catch (e) {
      emit(state.copyWith(cadState: ProcessState.error));
      debugPrint("cadastralParcel error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCtx();
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("cadastralParcel ${error.toString()}");
    } finally {
      emit(state.copyWith(cadState: ProcessState.error));
    }
  }

  Future<EnterPriseData?> getEnterPriseData({String? filter}) async {
    try {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.loading));
      Map<String, String>? queryParameters;
      if (filter != null) {
        // Filters and Fields
        queryParameters = {
          'fields': jsonEncode(['*']), // Request all fields
          'filters': jsonEncode([
            ['cadastral_parent', '=', filter]
          ])
        };
      }
      var res = await ApiHelper().getEnterPrise(queryParameters);
      emit(state.copyWith(
          enterPriseLoadingState: ProcessState.done, enterPriseData: res));
    } on ApiFailure catch (e) {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
      debugPrint("Enterprise error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getCtx();
      } else {
        getCtx();
      }
    } catch (error) {
      debugPrint("EnterPrise ${error.toString()}");
    } finally {
      emit(state.copyWith(enterPriseLoadingState: ProcessState.error));
    }
  }

  Future<EnterPriseLegalForm> enterPriseLegalForm() async {
    try {
      var fields = '?fields=["name", "libel", "code"]';
      var res = await ApiHelper().enterPriseLegal(fields);
      return EnterPriseLegalForm.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<EnterPriseLegalForm> enterPriseTax() async {
    try {
      var fields = '?fields=["name", "libelle_regime", "code_regime"]';
      var res = await ApiHelper().enterPriseTaxRegime(fields);
      return EnterPriseLegalForm.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<EnterPriseLegalForm> enterPriseActivity() async {
    try {
      var fields = '?fields=["name", "libel", "activity_type_id"]';

      var res = await ApiHelper().enterPriseActivityType(fields);
      return EnterPriseLegalForm.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<EnterPriseLegalForm> enterPriseMainActivity() async {
    try {
      var fields = '?fields=["name", "libel", "activity_id"]';

      var res = await ApiHelper().enterPriseMainActivity(fields);
      return EnterPriseLegalForm.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  getTemplateData(context) async {
    try {
      var queryParameters = {
        'doctype': "Enterprise", // Request all fields
        'with_parent': "1"
      };
      var res = await ApiHelper().getTemplates(queryParameters);
      emit(state.copyWith(templateData: res));
      return true;
    } on ApiFailure catch (e) {
      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("getTemplateData error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        getTemplateData(context);
      } else {
        toast(getCtx(context)!, e.toString(), isError: true);
        return false;
      }
    } catch (e) {
      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("getTemplateData ${e.toString()}");
      return false;
    }
  }

  Future<TemplateDocs?>enterPriseSecondaryActivities(context, option) async {
    try {
      var queryParameters = {
        'doctype': option.toString().toLowerCase(), // Request all fields
        'with_parent': "1"
      };
      var res = await ApiHelper().getTemplates(queryParameters);
      return res.data;
    } on ApiFailure catch (e) {
      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("enterPriseSecondaryActivities error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        enterPriseSecondaryActivities(context, option);
      } else {
        toast(getCtx(context)!, e.toString(), isError: true);
        return TemplateDocs();
        rethrow;
      }
      return TemplateDocs();
    } catch (e) {

      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("enterPriseSecondaryActivities ${e.toString()}");
      // rethrow;
      return TemplateDocs();
    }
  }
  // void deleteSelectedRows(int enterpriseIndex, List<int> selectedRowIndices, List<Map<String, TextEditingController>> controllers) {
  //   final currentList = state.list;
  //   if (currentList != null && currentList.isNotEmpty) {
  //     // Sort selectedRowIndices in descending order to prevent index shifting
  //     selectedRowIndices.sort((a, b) => b.compareTo(a));
  //
  //     // Loop through selectedRowIndices and remove them
  //     for (int index in selectedRowIndices) {
  //       if (index >= 0 && index < controllers.length) {
  //         // Dispose of the controllers for the selected index
  //         for (var controller in controllers[index].values) {
  //           controller.dispose();
  //         }
  //
  //         // Remove the controller map for the selected index
  //         controllers.removeAt(index);
  //       }
  //     }
  //
  //     // Emit the updated state to reflect changes in the UI
  //     emit(SurveyState(list: currentList));
  //   }
  // }


  void deleteSelectedRows(List<int> selectedIndices, int enterPriseIndex, String? fieldName) {

    var formPostData = state.list![enterPriseIndex].formPostData![fieldName];
    if (formPostData is List && formPostData.isNotEmpty) {
      // Remove the element at index 0
      for (int index in selectedIndices.reversed) {
        formPostData.removeAt(index);
      }
    } else {
      print("formPostData is either not a List or is empty.");
    }
    state.list![enterPriseIndex].formPostData![fieldName!]=formPostData;
    emit(state.copyWith(list:state.list));
  }

addRow(parentName,enterPriseIndex){
  var newRow={};
  // int activityCount = int.tryParse(value) ?? 0; // Safely parse the integer
  if(parentName=="enterprise_secondary_activities"){
   Map<String,String> newRow = {
        "name_of_secondary_activities": "",
        "details_of_secondary_activities": "",
        "is_data_added": "Yes"
      };
    // Ensure "enterprise_secondary_activities" exists as a list, then add newRow
    if (state.list![enterPriseIndex].formPostData!["enterprise_secondary_activities"] == null) {
      state.list![enterPriseIndex].formPostData!["enterprise_secondary_activities"] = [newRow];
    } else {
      (state.list![enterPriseIndex].formPostData!["enterprise_secondary_activities"] as List).add(newRow);
    }

    emit(state.copyWith(list:state.list));

  }
  else if(parentName=="establishments"){
    Map<String,String> newRow={
      "name_of_establishment": "",
      "location_of_establishment": "",
      "is_data_added": "Yes"
    };
    if (state.list![enterPriseIndex].formPostData!["establishments"] == null) {
      state.list![enterPriseIndex].formPostData!["establishments"] = [newRow];
    } else {
      (state.list![enterPriseIndex].formPostData!["establishments"] as List).add(newRow);
    }

    emit(state.copyWith(list:state.list));
  }

  // Update the corresponding field in formPostData


}



  uploadFile(context, File file, index, key) async {
    try {
      var res = await ApiHelper().uploadFile(file);
      updateSurveyData(index, key, res["message"]["file_url"],
          isUpdateUI: true);
      return true;
    } on ApiFailure catch (e) {
      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("uploadFile error ${e.message.toString()}");
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        uploadFile(context, file, index, key);
      } else {
        toast(getCtx(context)!, e.toString(), isError: true);
        return false;
      }
    } catch (e) {
      // toast(getCtx(context)!, e.toString(), isError: true);
      debugPrint("uploadFile ${e.toString()}");
      return false;
    }
  }

  Future<void> createSurvey(
    CadastralData cadastral,
    String status,
  ) async {
    try {
      final ctx = getCtx(); // Store the context once
      if (ctx == null) return;

      showLoader(ctx);

      for (var e in state.list ?? []) {
        if ((e.formPostData ?? {}).isNotEmpty) {
          // Assign current location
          e.formPostData!["latitude"] = cadastral.latitude;
          e.formPostData!["longitude"] = cadastral.longitude;
          e.formPostData!["cadastral_parent"] = cadastral.name;

          try {
            await ApiHelper().createSurvey(e.formPostData ?? {});
          } on ApiFailure catch (e) {
            debugPrint("createSurvey error: ${e.message}");

            if (e.code == 403) {
              // Token refresh logic
              await ctx.read<AuthCubit>().refreshToken();
              await createSurvey(
                  cadastral, status); // Reattempt after refreshing token
              return; // Avoid proceeding further after retry
            } else {
              const errorIndicator = "InvalidPhoneNumberError:";

              // Check if the error contains the indicator phrase
              if (e.message.contains(errorIndicator)) {
                // Extract the substring after "InvalidPhoneNumberError:"
                final displayedError = e.message.split(errorIndicator).last.trim();
                toast(ctx, displayedError.toString(), isError: true);
              } else {
                toast(ctx, e.message.toString(), isError: true);
                print("Unknown error"); // Handle cases where the error is different
              }

              return; // Exit on error
            }
          } catch (e) {
            toast(ctx, e.toString(), isError: true);
            debugPrint("createSurvey error: ${e.toString()}");
            return; // Exit on exception
          }
        }
      }

      await createCadPlot(data: cadastral, status: status);
      emit(state.copyWith(list: []));
      await getCadastralSurveyData(); // Clear list after successful operations

      hideLoading(ctx);
      toast(ctx, tr("surveyCreatedSuccessfully"), isError: false);
    } catch (e) {
      final ctx = getCtx();
      if (ctx != null) {

        hideLoading(ctx);
        toast(ctx, e.toString(), isError: true);
      }
    }
  }

  changeCurrentLocation(Stream<Position> currentLoc) {
    emit(state.copyWith(currentPosition: currentLoc));
  }

  Future<void> createCadPlot({CadastralData? data, String? status}) async {
    final ctx = getCtx();
    try {
      // Store the context once
      if (ctx == null) return;
      var body = {
        "status": status,
      };
      // showLoader(ctx);
      await ApiHelper().updateCadPlot(body, data?.name ?? "");

      // hideLoading(ctx);
    } on ApiFailure catch (e) {
      debugPrint("createSurvey error: ${e.message}");

      if (e.code == 403) {
        // Token refresh logic
        await ctx?.read<AuthCubit>().refreshToken();
        await createCadPlot(
            data: data, status: status); // Reattempt after refreshing token
        return; // Avoid proceeding further after retry
      } else {
        toast(ctx!, e.message.toString(), isError: true);
        return; // Exit on error
      }
    } catch (e) {
      final ctx = getCtx();
      if (ctx != null) {
        hideLoading(ctx);
        toast(ctx, e.toString(), isError: true);
      }
    }
  }

  Future<CadastralData?> createGeoCadPlot(
      {GeoSpatialData? data, lat, long}) async {
    final ctx = getCtx();
    try {
      // Store the context once
      if (ctx == null) return null;
      var body = {
        "section": data?.message?.section ?? "",
        "ilots": "",
        "lots": data?.message?.lots,
        "cadastral_parcel": data?.message?.cadastralParcel,
        "cadastral_parcel_address": data?.message?.address,
        "user": ctx.read<AuthCubit>().state.userData?.data?.name ?? "",
        "latitude": lat,
        "longitude": long,
        "status": "À faire",
        "survey":
            "{\"type\":\"FeatureCollection\",\"features\":[{\"type\":\"Feature\",\"properties\":{},\"geometry\":{\"type\":\"Point\",\"coordinates\":[${lat},${long}]}}]}"
      };

      showLoader(ctx);
      var res = await ApiHelper().createCadPlot(body);
      // emit(state.copyWith(cadastralData: res?.data));

      hideLoading(ctx);
    } on ApiFailure catch (e) {
      debugPrint("createSurvey error: ${e.message}");

      if (e.code == 403) {
        // Token refresh logic
        await ctx?.read<AuthCubit>().refreshToken();
        await createGeoCadPlot(data: data); // Reattempt after refreshing token
      } else {
        toast(ctx!, e.message.toString(), isError: true);
      }
    } catch (e) {
      final ctx = getCtx();
      if (ctx != null) {
        hideLoading(ctx);
        toast(ctx, e.toString(), isError: true);
      }
    }
  }
}

enum ProcessState {
  none,
  loading,
  done,
  error,
}

class SurveyState {
  LatLng? currentLocation = const LatLng(0, 0);
  List<EnterPriseData>? list = [];
  ProcessState? cadState;
  ProcessState? enterPriseLoadingState;
  Template? templateData;
  GeoSpatialData? geoSpatialData;
  CadestralSurveyData? cadastralParcel;
  CadastralData? cadastralData;
  CadastralCadPlot? cadastralCadPlot;
  CadestralSurveyData? completedCadastralParcel;
  EnterPriseDetailData? enterPriseData;
  Placemark? getCurrentAddress = const Placemark();
  GetAllSurveyModel? getAllSurveyModel;
  Stream<Position>? currentPosition;

  // bool isLoading = false;
  // bool isEnterPriseLoading = false;
  SurveyState(
      {this.list,
      this.cadState = ProcessState.none,
      this.enterPriseLoadingState = ProcessState.none,
      this.currentLocation,
      this.cadastralData,
      this.cadastralParcel,
      this.templateData,
      this.enterPriseData,
      this.completedCadastralParcel,
      this.geoSpatialData,
      this.cadastralCadPlot,
      this.getAllSurveyModel,
      this.currentPosition,
      this.getCurrentAddress});

  SurveyState copyWith({
    List<EnterPriseData>? list,
    LatLng? currentLocation,
    ProcessState? cadState,
    Template? templateData,
    GeoSpatialData? geoSpatialData,
    CadestralSurveyData? cadastralParcel,
    CadastralData? cadastralData,
    CadastralCadPlot? cadastralCadPlot,
    CadestralSurveyData? completedCadastralParcel,
    EnterPriseDetailData? enterPriseData,
    Placemark? getCurrentAddress = const Placemark(),
    GetAllSurveyModel? getAllSurveyModel,
    ProcessState? enterPriseLoadingState,
    Stream<Position>? currentPosition,
  }) =>
      SurveyState(
        list: list ?? this.list,
        currentLocation: currentLocation ?? this.currentLocation,
        cadState: cadState ?? this.cadState,
        templateData: templateData ?? this.templateData,
        geoSpatialData: geoSpatialData ?? this.geoSpatialData,
        cadastralCadPlot: cadastralCadPlot ?? this.cadastralCadPlot,
        cadastralData: cadastralData ?? this.cadastralData,
        cadastralParcel: cadastralParcel ?? this.cadastralParcel,
        completedCadastralParcel:
            completedCadastralParcel ?? this.completedCadastralParcel,
        enterPriseData: enterPriseData ?? this.enterPriseData,
        getCurrentAddress: getCurrentAddress ?? this.getCurrentAddress,
        getAllSurveyModel: getAllSurveyModel ?? this.getAllSurveyModel,
        enterPriseLoadingState:
            enterPriseLoadingState ?? this.enterPriseLoadingState,
        currentPosition: currentPosition ?? this.currentPosition,
      );
}
