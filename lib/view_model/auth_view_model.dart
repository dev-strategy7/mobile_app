//
// import 'package:flutter/material.dart';
// import 'package:survey_app/helper/api_helper.dart';
// import 'package:survey_app/helper/dependency.dart';
// import 'package:survey_app/helper/dialog_helper.dart';
// import 'package:survey_app/helper/shared_preference_helper.dart';
// import 'package:survey_app/model/user_model.dart';
//
// class AuthViewModel extends ChangeNotifier {
//   bool _isLoading = false;
// UserData? userData;
//   get isLoading => _isLoading;
//
//   login(body) async {
//     try {
//       _isLoading=true;
//       notifyListeners();
//       var res = await ApiHelper().getToken(body);
//       SharedPreferenceHelper().setToken(res.accessToken ?? "");
//       SharedPreferenceHelper().setRefreshToken(res.refreshToken ?? "");
//       _isLoading=false;
//       notifyListeners();
//       return true;
//     } on ApiFailure catch (e) {
//       _isLoading=false;
//       notifyListeners();
//       toast(getCtx()!, e.toString(), isError: true);
//       debugPrint("login Api error ${e.message.toString()}");
//       return false;
//     } catch (e) {
//       _isLoading=false;
//       notifyListeners();
//       toast(getCtx()!, e.toString(), isError: true);
//       debugPrint("login error ${e.toString()}");
//
//       return false;
//     }
//   }
//
//   changeLanguage(body)async{
//     var data={
//       "language":body
//     };
//     try {
//       var res= await ApiHelper().updateUser(data);
//       return res;
//     } on ApiFailure catch (e) {
//       debugPrint("Language Api error ${e.message.toString()}");
//       return false;
//     } catch (e) {
//       debugPrint("Language error ${e.toString()}");
//       return false;
//     }
//   }
//
//   signUp(body) async {
//
//     try {
//       var res=await ApiHelper().signup(body);
//       toast(getCtx()!, res["message"][1],
//           isError: false);
//       return true;
//     } on ApiFailure catch (e) {
//       toast(getCtx()!, e.message.toString(), isError: true);
//       debugPrint("login Api error ${e.message.toString()}");
//       return false;
//     } catch (e) {
//       toast(getCtx()!, e.toString(), isError: true);
//       debugPrint("login error ${e.toString()}");
//       return false;
//     }
//   }
// getUserData() async {
//   try {
//     var res=await ApiHelper().getUserDetail();
//     userData=res;
//     notifyListeners();
//
//   } on ApiFailure catch (e) {
//     // toast(getCtx()!, e.toString(), isError: true);
//     if (e.code == 403||e.code == 401) {
//       await refreshToken();
//       getUserData();
//     }
//     debugPrint("login Api error ${e.message.toString()}");
//   } catch (e) {
//     toast(getCtx()!, e.toString(), isError: true);
//     debugPrint("login error ${e.toString()}");
//   }
// }
//   refreshToken() async {
//     try {
//       var refreshToken = SharedPreferenceHelper().getRefreshToken();
//       var body = {
//         "grant_type": "refresh_token",
//         "refresh_token": refreshToken,
//         "redirect_uri": environment.redirectUrl,
//         "client_id": environment.clientId
//       };
//       var res = await ApiHelper().getToken(body);
//       SharedPreferenceHelper().setToken(res.accessToken ?? "");
//       SharedPreferenceHelper().setRefreshToken(res.refreshToken ?? "");
//     } on ApiFailure catch (e) {
//       toast(getCtx()!, e.toString(), isError: true);
//       debugPrint("refreshToken Api error ${e.message.toString()}");
//     } catch (e) {
//       toast(getCtx()!, e.toString(), isError: true);
//       debugPrint("refreshToken error ${e.toString()}");
//     }
//   }
//   logout(){
//     SharedPreferenceHelper().logout();
//   }
// }
