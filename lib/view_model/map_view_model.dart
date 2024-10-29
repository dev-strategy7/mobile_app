// import 'dart:convert';
// import 'dart:io';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:provider/provider.dart';
// import 'package:survey_app/helper/api_helper.dart';
// import 'package:survey_app/helper/dependency.dart';
// import 'package:survey_app/helper/dialog_helper.dart';
// import 'package:survey_app/helper/map_helper.dart';
// import 'package:survey_app/model/cadastral_cad_plot_model.dart';
// import 'package:survey_app/model/cadestral_survey_model.dart';
// import 'package:survey_app/model/enterprise_data_model.dart';
// import 'package:survey_app/model/enterprise_legal_form_model.dart';
// import 'package:survey_app/model/geo_spatial_data.dart';
// import 'package:survey_app/model/get_all_form_data.dart';
// import 'package:survey_app/model/template_model.dart';
// import 'package:survey_app/view_model/auth_view_model.dart';
//
// class SurveyViewModel extends ChangeNotifier {

// LatLng _currentLocation = const LatLng(0, 0);
//   List<EnterPriseData> list = [];
//   Template? templateData;
//   GeoSpatialData? geoSpatialData;
//   CadestralSurveyData? cadastralParcel;
//   CadastralData? cadastralData;
//   CadastralCadPlot? cadastralCadPlot;
//   CadestralSurveyData? completedCadastralParcel;
//   EnterPriseDetailData? enterPriseData;
//   Placemark _getCurrentAddress = const Placemark();
//   GetAllSurveyModel? getAllSurveyModel;
//   bool isLoading = false;
//   bool isEnterPriseLoading = false;
//
//   get currentLocation => _currentLocation;
//
//   get getCurrentAddress => _getCurrentAddress;
//   var long = '';
//   var lat = '';
//
//   getCurrentLocation() async {
//     var currentPosition = await MapHelper().getCurrentLocation();
//     _currentLocation = currentPosition;
//     _getCurrentAddress = (await MapHelper().getAddressFromLatLng(
//         _currentLocation.latitude, _currentLocation.longitude))!;
//     notifyListeners();
//   }
//
//   changeCurrentLocation(currentLocation) {
//     _currentLocation =
//         LatLng(currentLocation.latitude, currentLocation.longitude);
//     notifyListeners();
//   }
//
//   // Method to update the data of a specific ent object
//   void updateSurveyData(int index, String key, dynamic value,
//       {bool? isUpdateUI = false}) {
//     list[index].formPostData![key] = value;
//     if (isUpdateUI == true) {
//       notifyListeners();
//     }
//   }
//
//   setMandatoryField(String fieldName, bool isRequired) {
//     templateData?.data?.docs![0].fields?.forEach((element) {
//       if (element.fieldName == fieldName) {
//         element.required = isRequired ? 1 : 0;
//       }
//     });
//     notifyListeners();
//   }
//
//   emptySurveyData(index) {
//     list[index].formPostData!.clear();
//     notifyListeners();
//   }
//
//   addInEnterpriseName(index) {
//     list[index].formPostData?.forEach((e, _) {
//       if (e.contains("name_or_business_name")) {
//         list[index].companyName =
//             list[index].formPostData!["name_or_business_name"];
//       }
//     });
//     notifyListeners();
//   }
//
//   emptyData() {
//     list = [];
//     notifyListeners();
//   }
//
//   Future<GeoSpatialData?> getGeoSpatialData(body) async {
//     try {
//       long = body["long"];
//       lat = body["lat"];
//       var res = await ApiHelper().geoMapSpatialData(body);
//       geoSpatialData = res;
//       notifyListeners();
//       if (geoSpatialData != null) {
//         if (geoSpatialData?.message?.cadastralParcel?.isNotEmpty ?? false) {
//           await createGeoCadPlot(data: geoSpatialData);
//         }
//       }
//       return geoSpatialData;
//     } on ApiFailure catch (e) {
//       debugPrint("getGeoSpatialData error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         getCtx();
//       } else {
//         getCtx();
//       }
//     } catch (error) {
//       debugPrint("getGeoSpatialData ${error.toString()}");
//     }
//   }
//
//   Future<CadestralSurveyData?> getCadastralSurveyData({String? filter}) async {
//     try {
//       // isLoading = true;
//       // notifyListeners();
//       String? filters;
//       Map<String, String>? queryParameters;
//
//       if (filter != null) {
//         // filters='&filters=[["status", "in", [$filter]]]';
//       }
//       var countRes = await ApiHelper().getCount();
//
//       queryParameters = {
//         'fields': jsonEncode(['*']),
//         'limit_page_length': countRes.toString(),
//         'order_by': 'creation desc',
//       };
//       var res = await ApiHelper().getSurveyData(queryParameters);
//       cadastralParcel = res;
//       isLoading = false;
//       notifyListeners();
//     } on ApiFailure catch (e) {
//       isLoading = false;
//       notifyListeners();
//       debugPrint("cadastralParcel error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         getCtx();
//       } else {
//         getCtx();
//       }
//     } catch (error) {
//       debugPrint("cadastralParcel ${error.toString()}");
//     } finally {
//       isLoading = false;
//       notifyListeners();
//     }
//   }
//
//
//
//   Future<EnterPriseData?> getEnterPriseData({String? filter}) async {
//     try {
//       isEnterPriseLoading = true;
//       notifyListeners();
//       Map<String, String>? queryParameters;
//       if (filter != null) {
//         // Filters and Fields
//         queryParameters = {
//           'fields': jsonEncode(['*']), // Request all fields
//           'filters': jsonEncode([
//             ['cadastral_parent', '=', filter]
//           ])
//         };
//       }
//       var res = await ApiHelper().getEnterPrise(queryParameters);
//       enterPriseData = res;
//       notifyListeners();
//     } on ApiFailure catch (e) {
//       debugPrint("Enterprise error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         getCtx();
//       } else {
//         getCtx();
//       }
//     } catch (error) {
//       debugPrint("EnterPrise ${error.toString()}");
//     } finally {
//       isEnterPriseLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<EnterPriseLegalForm> enterPriseLegalForm() async {
//     try {
//       var fields = '?fields=["name", "libel", "code"]';
//       var res = await ApiHelper().enterPriseLegal(fields);
//       return EnterPriseLegalForm.fromJson(res);
//     } catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<EnterPriseLegalForm> enterPriseTax() async {
//     try {
//       var fields = '?fields=["name", "libelle_regime", "code_regime"]';
//       var res = await ApiHelper().enterPriseTaxRegime(fields);
//       return EnterPriseLegalForm.fromJson(res);
//     } catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<EnterPriseLegalForm> enterPriseActivity() async {
//     try {
//       var fields = '?fields=["name", "libel", "activity_type_id"]';
//
//       var res = await ApiHelper().enterPriseActivityType(fields);
//       return EnterPriseLegalForm.fromJson(res);
//     } catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<EnterPriseLegalForm> enterPriseMainActivity() async {
//     try {
//       var fields = '?fields=["name", "libel", "activity_id"]';
//
//       var res = await ApiHelper().enterPriseMainActivity(fields);
//       return EnterPriseLegalForm.fromJson(res);
//     } catch (e) {
//       rethrow;
//     }
//   }
//
//   addEnterPrise() {
//     try {
//       list.add(EnterPriseData(
//           companyName: "${tr("enterprise")} ${list.length + 1}",
//           formPostData: {}));
//       notifyListeners();
//     } catch (e) {
//      toast(getCtx()!, e.toString(),isError: true);
//     }
//   }
//
//   getTemplateData(context) async {
//     try {
//       var queryParameters = {
//         'doctype': "Enterprise", // Request all fields
//         'with_parent': "1"
//       };
//       var res = await ApiHelper().getTemplates(queryParameters);
//       templateData = res;
//       notifyListeners();
//       return true;
//     } on ApiFailure catch (e) {
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("getTemplateData error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         getTemplateData(context);
//       } else {
//         toast(getCtx(context)!, e.toString(), isError: true);
//         return false;
//       }
//     } catch (e) {
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("getTemplateData ${e.toString()}");
//       return false;
//     }
//   }
//
//   getSurveyData(context) async {
//     try {
//       isLoading = true;
//       notifyListeners();
//       var res = await ApiHelper().getAllSurvey();
//       getAllSurveyModel = res;
//       isLoading = false;
//       notifyListeners();
//       return true;
//     } on ApiFailure catch (e) {
//       isLoading = false;
//       notifyListeners();
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("getSurveyData error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         getSurveyData(context);
//       } else {
//         toast(getCtx(context)!, e.toString(), isError: true);
//         return false;
//       }
//     } catch (e) {
//       isLoading = false;
//       notifyListeners();
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("getSurveyData ${e.toString()}");
//       return false;
//     }
//   }
//
//   uploadFile(context, File file, index, key) async {
//     try {
//       var res = await ApiHelper().uploadFile(file);
//       updateSurveyData(index, key, res["message"]["file_url"],
//           isUpdateUI: true);
//       notifyListeners();
//       return true;
//     } on ApiFailure catch (e) {
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("uploadFile error ${e.message.toString()}");
//       if (e.code == 403) {
//         await getCtx()!.read<AuthViewModel>().refreshToken();
//         uploadFile(context, file, index, key);
//       } else {
//         toast(getCtx(context)!, e.toString(), isError: true);
//         return false;
//       }
//     } catch (e) {
//       // toast(getCtx(context)!, e.toString(), isError: true);
//       debugPrint("uploadFile ${e.toString()}");
//       return false;
//     }
//   }
//
//   Future<void> createSurvey(
//     CadastralData cadastral,
//     String status,
//   ) async {
//     try {
//       final ctx = getCtx(); // Store the context once
//       if (ctx == null) return;
//
//       showLoader(ctx);
//
//       for (var e in list) {
//         if ((e.formPostData ?? {}).isNotEmpty) {
//           // Assign current location
//           e.formPostData!["latitude"] = cadastral.latitude;
//           e.formPostData!["longitude"] = cadastral.longitude;
//           e.formPostData!["cadastral_parent"] = cadastral.name;
//
//           try {
//             await ApiHelper().createSurvey(e.formPostData ?? {});
//           } on ApiFailure catch (e) {
//             debugPrint("createSurvey error: ${e.message}");
//
//             if (e.code == 403) {
//               // Token refresh logic
//               await ctx.read<AuthViewModel>().refreshToken();
//               await createSurvey(
//                   cadastral, status); // Reattempt after refreshing token
//               return; // Avoid proceeding further after retry
//             } else {
//               toast(ctx, e.message.toString(), isError: true);
//               return; // Exit on error
//             }
//           } catch (e) {
//             toast(ctx, e.toString(), isError: true);
//             debugPrint("createSurvey error: ${e.toString()}");
//             return; // Exit on exception
//           }
//         }
//       }
//
//       await createCadPlot(data: cadastral, status: status);
//       list.clear();
//       await getCadastralSurveyData(); // Clear list after successful operations
//       notifyListeners();
//
//       hideLoading(ctx);
//       toast(ctx, "Survey Created Successfully", isError: false);
//     } catch (e) {
//       final ctx = getCtx();
//       if (ctx != null) {
//         hideLoading(ctx);
//         toast(ctx, "An error occurred: ${e.toString()}", isError: true);
//       }
//     }
//   }
//
//   Future<void> createCadPlot({CadastralData? data, String? status}) async {
//     final ctx = getCtx();
//     try {
//       // Store the context once
//       if (ctx == null) return;
//       var body = {
//         // "section": data?.section??"",
//         // "ilots": "",
//         // "lots": data?.lots,
//         // "cadastral_parcel": data?.cadastralParcel,
//         // "cadastral_parcel_address": data?.cadastralParcelAddress,
//         // "user":ctx.read<AuthViewModel>().userData?.data?.name??"",
//         // "latitude": data?.latitude,
//         // "created_datetime": data?. createdDatetime,
//         // "longitude": data?.longitude,
//         "status": status,
//         // "survey":
//         //     "{\"type\":\"FeatureCollection\",\"features\":[{\"type\":\"Feature\",\"properties\":{},\"geometry\":{\"type\":\"Point\",\"coordinates\":[${data?.latitude},${data?.longitude}]}}]}"
//       };
//
//       // showLoader(ctx);
//
//       await ApiHelper().updateCadPlot(body, data?.name ?? "");
//       notifyListeners();
//       // hideLoading(ctx);
//     } on ApiFailure catch (e) {
//       debugPrint("createSurvey error: ${e.message}");
//
//       if (e.code == 403) {
//         // Token refresh logic
//         await ctx?.read<AuthViewModel>().refreshToken();
//         await createCadPlot(
//             data: data, status: status); // Reattempt after refreshing token
//         return; // Avoid proceeding further after retry
//       } else {
//         toast(ctx!, e.message.toString(), isError: true);
//         return; // Exit on error
//       }
//     } catch (e) {
//       final ctx = getCtx();
//       if (ctx != null) {
//         hideLoading(ctx);
//         toast(ctx, "An error occurred: ${e.toString()}", isError: true);
//       }
//     }
//   }
//
//   Future<CadastralData?> createGeoCadPlot({GeoSpatialData? data}) async {
//     final ctx = getCtx();
//     try {
//       // Store the context once
//       if (ctx == null) return null;
//       var body = {
//         "section": data?.message?.section ?? "",
//         "ilots": "",
//         "lots": data?.message?.lots,
//         "cadastral_parcel": data?.message?.cadastralParcel,
//         "cadastral_parcel_address": data?.message?.address,
//         "user": ctx.read<AuthViewModel>().userData?.data?.name ?? "",
//         "latitude": lat,
//         "longitude": long,
//         "status": "À faire",
//         "survey":
//             "{\"type\":\"FeatureCollection\",\"features\":[{\"type\":\"Feature\",\"properties\":{},\"geometry\":{\"type\":\"Point\",\"coordinates\":[${lat},${long}]}}]}"
//       };
//
//       showLoader(ctx);
//       var res = await ApiHelper().createCadPlot(body);
//       cadastralData = res.data as CadastralData?;
//       notifyListeners();
//       // if(cadastralData!=null){
//       //   CadastralData cadastralData=CadastralData(name:cadastralCadPlot?.data?.name,owner:cadastralCadPlot?.data?.owner,
//       //     creation:cadastralCadPlot?.data?.creation,modified: cadastralCadPlot?.data?.modified,modifiedBy: cadastralCadPlot?.data?.modifiedBy,docstatus: cadastralCadPlot?.data?.docstatus,
//       //       idx: cadastralCadPlot?.data?.idx,section: cadastralCadPlot?.data?.section,ilots: cadastralCadPlot?.data?.ilots
//       //       ,lots: cadastralCadPlot?.data?.lots, cadastralParcel: cadastralCadPlot?.data?.cadastralParcel,cadastralParcelAddress: cadastralCadPlot?.data?.cadastralParcelAddress,
//       //     user:cadastralCadPlot?.data?.user,latitude: lat,createdDatetime: cadastralCadPlot?.data?.createdDatetime,longitude: long,
//       //     status: cadastralCadPlot?.data?.status,survey: cadastralCadPlot?.data?.survey
//       //   );
//       // }
//
//       hideLoading(ctx);
//     } on ApiFailure catch (e) {
//       debugPrint("createSurvey error: ${e.message}");
//
//       if (e.code == 403) {
//         // Token refresh logic
//         await ctx?.read<AuthViewModel>().refreshToken();
//         await createGeoCadPlot(data: data); // Reattempt after refreshing token
//       } else {
//         toast(ctx!, e.message.toString(), isError: true);
//       }
//     } catch (e) {
//       final ctx = getCtx();
//       if (ctx != null) {
//         hideLoading(ctx);
//         toast(ctx, "An error occurred: ${e.toString()}", isError: true);
//       }
//     }
//   }
// }
