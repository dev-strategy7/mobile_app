import 'dart:convert';
import 'dart:io';

import 'package:REPAE/service/connectivity_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/model/auth_model.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/geo_spatial_data.dart';
import 'package:REPAE/model/get_all_form_data.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/model/user_model.dart';

import 'api_constant.dart';
import 'dependency.dart';
import 'dev_env.dart';
import 'dialog_helper.dart';
import 'env.dart';
import 'shared_preference_helper.dart';

enum Method { post, get, put, patch, delete }

Env environment = ProdEnv();

final baseUrl = environment.hostUrl;

class ApiHelper {
  Future<AuthTokenModel> getToken(Map body) async {
    // Encode the body manually
    String encodedBody = body.keys
        .map((key) =>
    '${Uri.encodeComponent(key)}=${Uri.encodeComponent(body[key]!)}')
        .join('&');
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.getTokenConstant}", encodedBody,
          isForm: true, method: Method.post);
      print(res);
      return AuthTokenModel.fromJson(res);
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }
  getCadastralStatus(name)async{
    try{
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.createCadastral}/$name",{},
          method: Method.get);
      return res['data']['status'];
    }catch(e){
      rethrow;
    }
  }

  checkTokenValidity()async{
    try{
      var token=await SharedPreferenceHelper().getToken();
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.checkTokenValid}",{
            "token": token,
           "token_type_hint":"access_token"
      },
          method: Method.post);
      return res['active'];
    }catch(e){
      rethrow;
    }
  }
   municipalityList()async{
    try{
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.geoServerLayers}${'?fields=["municipality","region"]'}",{},
          method: Method.get);
      return res['data'];
    }catch(e){
      rethrow;
    }
  }
  regionsList()async{
    try{
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.regions}${'?fields=["name"]'}",{},
          method: Method.get);
      return res['data'];
    }catch(e){
      rethrow;
    }
  }

  uploadFile(file) async {
    try {
      List<File> files = [];

      for (var f in file) {
        files.add(File(f));
      }
      // var res=await makeReq("$baseUrl${ApiConstant.uploadFile}", file,method: Method.post);
      var res = await makeReqWithoutSSLChecking(
        "$baseUrl${ApiConstant.uploadFile}",
        {"is_private": 0},
        method: Method.post,
        isMultipart: true,
        files: files,
      );
      return res;
      // return LoginResponse.fromJson(res);
    } on ApiFailure catch (e) {
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        uploadFile(file);
      } else {
        // hideLoading(context);
        toast(getCtx()!, e.message.toString(), isError: true);
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }

  createSurvey(Map body) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.singleCreateAndUpload}", body,
          method: Method.post);
      return res['message'];
      // return LoginResponse.fromJson(res);
    } on ApiFailure catch (e) {
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        await createSurvey(body);
      } else {
        var cleanMsg = cleanErrorMessage(e.message.toString());
        toast(getCtx()!, cleanMsg, isError: true);
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }

  updateSurvey(Map body) async {
    var modifiedBody = removeSpecificKeys(body, ["creation", "modified"]);
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.singleCreateAndUpload}", modifiedBody,
          method: Method.put);
      return res['message'];
      // return LoginResponse.fromJson(res);
    } on ApiFailure catch (e) {
      if (e.code == 403) {
        await getCtx()!.read<AuthCubit>().refreshToken();
        createSurvey(body);
      } else {
        const errorIndicator = "InvalidPhoneNumberError:";
        // Check if the error contains the indicator phrase
        if (e.message.contains(errorIndicator)) {
          var cleanMsg = cleanErrorMessage(e.message.toString(), isPhone: true);
          toast(getCtx()!, cleanMsg, isError: true);
        }
        else {
          var cleanMsg = cleanErrorMessage(e.message.toString());
          toast(getCtx()!, cleanMsg, isError: true);
        }
      }
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
    }
  }

  enterPriseTaxRegime(String? fields, fieldName) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.enterPriseTaxRegime}$fieldName${fields ?? ""}",
          {},
          method: Method.get);

      return EnterPriseLegalForm.fromJson(res);
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  enterPriseActivityType(String? fields) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.enterPriseActivityType}${fields ?? ""}", {},
          method: Method.get);
      return res;
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  enterPriseMainActivity(String? fields) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.enterPriseMainActivity}${fields ?? ""}", {},
          method: Method.get);
      return res;
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  enterPriseLegal(String? fields) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.enterPriseLegalForm}${fields ?? ""}", {},
          method: Method.get);
      return res;
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  updateCadPlot(Map body, String name) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.createCadastral}/$name", body,
          method: Method.put);
      return res;
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  createCadPlot(Map body) async {
    // Encode the body manual
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.createCadastral}", body,
          method: Method.post);
      return CadastralData.fromJson(res['data']);
    } catch (e) {
      rethrow;
    }
  }

  Future<GeoSpatialData?> geoMapSpatialData(body) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.geoSpatialData}",
          body,
          method: Method.get);
      if (res == null) return null;
      return GeoSpatialData.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }
   geoServerLayers() async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.geoServerLayers}${'?fields=["geoserver_layer_name", "municipality", "initial_geoserver_layer_name"]'}",
          {},
          method: Method.get);
      if (res == null) return null;
      return res;
    } catch (e) {
      rethrow;
    }
  }

  updateUser(body) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.language}",
          body,
          method: Method.put);
      return res;
    } catch (e) {
      rethrow;
    }
  }

  Future<CadestralSurveyData>  getSurveyData(queryData) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.cadastralParcel}",
          queryData,
          method: Method.get);
      return CadestralSurveyData.fromJson(res);
      
    } catch (e) {
      rethrow;
    }
  }

  getCount(body) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.getCount}",
          body,
          method: Method.post);
      return res['message'];
    } catch (e) {
      rethrow;
    }
  }

  getEnterPrise(queryString) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.enterPrise}",
          queryString,
          method: Method.get);
      if(res!=null) {
        return EnterPriseDetailData.fromJson(res);
      } else {
        return EnterPriseDetailData();
      }
    } catch (e) {
      rethrow;
    }
  }

  signup(body) async {
    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.signUpConstant}", body,
          method: Method.post);
      return res;
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<Template> getTemplates(queryParameters) async {
    // Encode the body manually

    try {
      // var res = await ApiHelper.makeReq(
      //     "$baseUrl${ApiConstant.getTemplateConstant}", queryParameters,
      //     method: Method.get);
      var res;
      if(queryParameters['doctype']=="Enterprise"){
        // res=
      }
      if(res!=null){
        return Template.fromJson(res);
      }
      else{
        return Template();
      }
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  // Future<TemplateDocs> getSecondaryActivities(data) async {
  //   // Encode the body manually
  //
  //   try {
  //     var res = await ApiHelper.makeReq(
  //         "$baseUrl${ApiConstant.secondaryActivities}$data", {},
  //         method: Method.get);
  //     if(res!=null){
  //       return TemplateDocs.fromJson(res);
  //
  //     }
  //     else{
  //       return TemplateDocs();
  //     }
  //     // return LoginResponse.fromJson(res);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  // Future<TemplateDocs> getEstablishments() async {
  //   // Encode the body manually
  //
  //   try {
  //     var res = await ApiHelper.makeReq(
  //         "$baseUrl${ApiConstant.establishments}",{},
  //         method: Method.get);
  //     return TemplateDocs.fromJson(res);
  //     // return LoginResponse.fromJson(res);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  Future<GetAllSurveyModel> getAllSurvey() async {
    // Encode the body manually

    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.getAllSurvey}", {},
          method: Method.get);
      return GetAllSurveyModel.fromJson(res);
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserData> getUserDetail() async {
    // Encode the body manually

    try {
      var res = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.getUserDetail}", {},
          method: Method.get);
      var data = await ApiHelper.makeReq(
          "$baseUrl${ApiConstant.getUserDetailData}${res["message"]}", {},
          method: Method.get);
      return UserData.fromJson(data);
      // return LoginResponse.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  static Future makeReqWithoutSSLChecking(String uRl, dynamic body,
      {Method method = Method.post,
        bool retrying = false,
        bool isForm = false,
        bool isMultipart = false, // Added flag for multipart
        List<File>? files, // Added for file uploads
        bool showError = true}) async {
    final ioc = HttpClient();
    ioc.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    final https = IOClient(ioc);

    try {
      Uri url = Uri.parse(uRl);
      http.Response response;
      var token = await SharedPreferenceHelper().getToken();
      print(token);

      // Common headers
      var headers = isForm
          ? {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': "application/json",
      }
          : {
        'Content-Type': 'application/json',
        'authorization': "Bearer $token",
      };

      try {
        debugPrint(
            "API : ${method.toString()} url : $url \nrequest : ${body
                .toString()}");

        if (isMultipart && files != null && files.isNotEmpty) {
          // Handling multipart request
          var request = http.MultipartRequest(
              method
                  .toString()
                  .split('.')
                  .last
                  .toUpperCase(), url);
          request.headers.addAll(headers);

          // Adding files to the request
          for (var file in files) {
            request.files.add(await http.MultipartFile.fromPath(
              'file', // Field name
              file.path,
              filename: file.path
                  .split("/")
                  .last,
            ));
          }

          // Adding form fields
          if (body != null && body is Map<String, dynamic>) {
            body.forEach((key, value) {
              request.fields[key] = value.toString();
            });
          }

          var streamedResponse = await request.send();
          response = await http.Response.fromStream(streamedResponse);
        } else {
          // Handling normal requests (non-multipart)
          switch (method) {
            case Method.post:
              response = await https.post(
                url,
                headers: headers,
                body: isForm ? body : jsonEncode(body),
                encoding: Encoding.getByName("utf-8"),
              );
              break;
            case Method.get:
              if (body != null &&
                  body is Map &&
                  body.isNotEmpty &&
                  body is Map<String, dynamic>) {
                String queryString = Uri(queryParameters: body).query;
                url = Uri.parse("$uRl?$queryString");
              }
              response = await https.get(url, headers: headers);
              break;
            case Method.put:
              response = await https.put(
                url,
                headers: headers,
                body: jsonEncode(body),
                encoding: Encoding.getByName("utf-8"),
              );
              break;
            case Method.patch:
              response = await https.patch(
                url,
                headers: headers,
                body: jsonEncode(body),
                encoding: Encoding.getByName("utf-8"),
              );
              break;
            case Method.delete:
              response = await https.delete(
                url,
                headers: headers,
                body: jsonEncode(body),
                encoding: Encoding.getByName("utf-8"),
              );
              break;
            default:
              response = await https.post(
                url,
                headers: headers,
                body: jsonEncode(body),
                encoding: Encoding.getByName("utf-8"),
              );
          }
        }
      } catch (e) {
        debugPrint(e.toString());
        if(e.toString().contains("SocketException")||e.toString().contains("Software caused connection")){
          throw ApiFailure(400, tr("checkInternet"));
        }
        else{
          throw ApiFailure(400, e.toString());
        }
      }

      debugPrint(
          "Response: ${response.body} , StatusCode: ${response.statusCode}");
      var statusCode = response.statusCode;

      if (statusCode == 200 || statusCode == 201) {
        return json.decode(response.body);
      } else if (statusCode == 204) {
        return "$method completed Successfully";
      } else if (statusCode == 413) {
        throw ApiFailure(response.statusCode,
            "Échec du téléchargement du fichier volumineux");
      } else if (statusCode == 400 || statusCode == 401) {
        var body = json.decode(response.body);
        if (body is Map && body.containsKey('message')) {
          if (body.containsKey('message') is List) {
            throw ApiFailure(statusCode, (body["message"][1] ?? "").toString());
          } else {
            throw ApiFailure(statusCode, (body["message"] ?? "").toString());
          }
        }
        if (body is Map && body.containsKey('error')) {
          throw ApiFailure(statusCode, (body["error"] ?? "").toString());
        }
        else if (body is Map && body.containsKey('exception')) {
          throw ApiFailure(statusCode, (body["exception"] ?? "").toString());
        } else {
          throw ApiFailure(statusCode, (body?["error"] ?? "").toString());
        }
      } else {
        var body = json.decode(response.body);
        if (body is Map && body.containsKey('error')) {
          throw ApiFailure(statusCode, (body["error"] ?? "").toString());
        } else if (body is Map && body.containsKey('exception')) {
          throw ApiFailure(statusCode, (body["exception"] ?? "").toString());
        }
        if (body is Map && body.containsKey('message')) {
          if (body.containsKey('message') is List) {
            throw ApiFailure(statusCode, (body["message"][1] ?? "").toString());
          } else {
            throw ApiFailure(statusCode, (body["message"] ?? "").toString());
          }
        }

        else {
          throw ApiFailure(statusCode, "Something went wrong");
        }
      }
    } on SocketException catch (_) {
      throw ApiFailure(404, "No Internet Connection");
    }
  }

  static Future makeReq(String uRl, dynamic body,
      {Method method = Method.post,
        bool retrying = false,
        bool isForm = false,
        bool isToken = false,
        bool showError = false}) async {
  //   if (!kIsWeb && Platform.isAndroid) {
    List<ConnectivityResult> connectivityStatus =
    await ConnectivityService().getConnectivityStatus();
    bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
        connectivityStatus.contains(ConnectivityResult.mobile);
    if(hasInternet){
      return await makeReqWithoutSSLChecking(uRl, body,
          method: method, isForm: isForm);
    }
    else{
      toast(getCtx()!, tr("checkInternet"),isError: true);
    }

  // }

    // try {
      // Uri url = Uri.parse(uRl);
      // http.Response response;
      // var token = await SharedPreferenceHelper().getToken();
      //
      // // Common headers
      // var headers = isForm
      //     ? {
      //   'Content-Type': 'application/x-www-form-urlencoded',
      //   'Accept': "application/json",
      // }
      //     : {
      //   'Content-Type': 'application/json',
      //   'authorization': "Bearer $token",
      // };
      // try {
      //   debugPrint(
      //       "API : ${method.toString()} url : $url \nrequest : ${body.toString()} \nheader: $headers");
      //   switch (method) {
      //     case Method.post:
      //       response = await http.post(url,
      //           headers: headers,
      //           body: jsonEncode(body),
      //           encoding: Encoding.getByName("utf-8"));
      //       break;
      //     case Method.get:
      //       if (body != null &&
      //           body is Map &&
      //           body.isNotEmpty &&
      //           body is Map<String, dynamic>) {
      //         String queryString = Uri(queryParameters: body).query;
      //         url = Uri.parse("$uRl?$queryString");
      //       }
      //       response = await http.get(url, headers: headers);
      //       break;
      //     case Method.put:
      //       response = await http.put(url,
      //           headers: headers,
      //           body: jsonEncode(body),
      //           encoding: Encoding.getByName("utf-8"));
      //       break;
      //     case Method.patch:
      //       response = await http.patch(url,
      //           headers: headers,
      //           body: jsonEncode(body),
      //           encoding: Encoding.getByName("utf-8"));
      //       break;
      //     case Method.delete:
      //       response = await http.delete(url,
      //           headers: headers,
      //           body: jsonEncode(body),
      //           encoding: Encoding.getByName("utf-8"));
      //       break;
      //
      //     default:
      //       response = await http.post(url,
      //           headers: headers,
      //           body: jsonEncode(body),
      //           encoding: Encoding.getByName("utf-8"));
      //   }
      // } catch (e) {
      //   debugPrint(e.toString());
      //   throw ApiFailure(400, e.toString());
      // }
      // debugPrint(
      //     "Response: ${response.body} , StatusCode: ${response.statusCode}");
      // var statusCode = response.statusCode;
      // if (statusCode == 200 || statusCode == 201) {
      //   return json.decode(response.body);
      // } else if (statusCode == 204) {
      //   return "$method completed Successfully";
      // } else if (statusCode == 400 || statusCode == 401) {
      //   var body = json.decode(response.body);
// if (showError) {
// Future.delayed(const Duration(milliseconds: 100), () {
//   customToast(
//     status: ToastStatusEnum.error,
//     message: body?["error"] ?? "Something Went Wrong",
//   );
// });
// }
//         if (body is Map && body.containsKey('error')) {
    //       throw ApiFailure(statusCode, (body["error"] ?? "").toString());
    //     } else {
    //       throw ApiFailure(statusCode, (body?["error"] ?? "").toString());
    //     }
    //   } else {
    //     var body = json.decode(response.body);
    //     if (body is Map && body.containsKey('error')) {
    //       throw ApiFailure(statusCode, (body["error"] ?? "").toString());
    //     } else {
    //       throw ApiFailure(statusCode, "Something went wrong");
    //     }
    //   }
    // } on SocketException catch (_) {
    //   throw ApiFailure(404, "No Internet Connection");
    // }
  }
}

class ApiFailure implements Exception {
  String message = "";
  int code = 400;

  ApiFailure(this.code, this.message);
}
