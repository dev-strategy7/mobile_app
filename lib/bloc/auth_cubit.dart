import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/helper/api_helper.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/shared_preference_helper.dart';
import 'package:REPAE/model/user_model.dart';
import 'package:REPAE/service/connectivity_service.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState());
  login(body) async {
    try {
      emit(state.copyWith(authState: Auth.loading));
      var res = await ApiHelper().getToken(body);
      SharedPreferenceHelper().setToken(res.accessToken ?? "");
      SharedPreferenceHelper().setRefreshToken(res.refreshToken ?? "");
      emit(state.copyWith(authState: Auth.authenticated));
      return true;
    } on ApiFailure catch (e) {
      emit(state.copyWith(authState: Auth.error));
      toast(getCtx()!, e.message, isError: true);
      debugPrint("login Api error ${e.message.toString()}");
      return false;
    } catch (e) {
      emit(state.copyWith(authState: Auth.error));
      toast(getCtx()!, e.toString(), isError: true);
      debugPrint("login error ${e.toString()}");

      return false;
    }
  }

  changeLanguage(body) async {
    var data = {"language": body};
    try {
      var res = await ApiHelper().updateUser(data);
      return res;
    } on ApiFailure catch (e) {
      if (e.code == 401) {
        await refreshToken();
        changeLanguage(body);
      } else if (e.code == 403) {
        toast(getCtx()!, tr("unauthorized"), isError: false);
        debugPrint("User do not have permission to access this api");
      }
      debugPrint("Language Api error ${e.message.toString()}");
      return false;
    } catch (e) {
      debugPrint("Language error ${e.toString()}");
      return false;
    }
  }

  signUp(body) async {
    try {
      emit(state.copyWith(authState: Auth.loading));
      var res = await ApiHelper().signup(body);
      toast(getCtx()!, res["message"][1], isError: false);
      emit(state.copyWith(authState: Auth.authenticated));
      return true;
    } on ApiFailure catch (e) {
      emit(state.copyWith(authState: Auth.error));
      toast(getCtx()!, e.message.toString(), isError: true);
      debugPrint("login Api error ${e.message.toString()}");
      return false;
    } catch (e) {
      emit(state.copyWith(authState: Auth.error));
      toast(getCtx()!, e.toString(), isError: true);
      debugPrint("login error ${e.toString()}");
      return false;
    }
  }

  getUserData() async {
    try {
      List<ConnectivityResult> connectivityStatus =
          await ConnectivityService().getConnectivityStatus();

      if (connectivityStatus.contains(ConnectivityResult.none)) {
        // No internet connection, fetch data from the local database
        var data = await DbHelper().getUserData();
        if (data != null) {
          emit(state.copyWith(userData: data));
          return true; // Successfully fetched data from local DB
        } else {
          // If no local data available, show a message or handle accordingly
          toast(getCtx()!, tr("noInternet"), isError: true);
          return false;
        }
      } else {
        emit(state.copyWith(authState: Auth.loading));
        var res = await ApiHelper().getUserDetail();
        emit(state.copyWith(authState: Auth.authenticated, userData: res));

        if (state.userData != null) {
          DbHelper().setUserData(state.userData);
        }
      }
    } on ApiFailure catch (e) {
      // toast(getCtx()!, e.toString(), isError: true);
      if (e.code == 403 || e.code == 401) {
        await refreshToken();
        await getUserData();
      }
      debugPrint("getUserData Api error ${e.message.toString()}");
    } catch (e) {
      emit(state.copyWith(authState: Auth.loading));
      toast(getCtx()!, e.toString(), isError: true);
      debugPrint("getUserData error ${e.toString()}");
    }
  }

  refreshToken() async {
    try {
      var refreshToken = SharedPreferenceHelper().getRefreshToken();
      var body = {
        "grant_type": "refresh_token",
        "refresh_token": refreshToken,
        "redirect_uri": environment.redirectUrl,
        "client_id": environment.clientId
      };
      var res = await ApiHelper().getToken(body);
      SharedPreferenceHelper().setToken(res.accessToken ?? "");
      SharedPreferenceHelper().setRefreshToken(res.refreshToken ?? "");
    } on ApiFailure catch (e) {
      toast(getCtx()!, e.message.toString(), isError: true);
      debugPrint("refreshToken Api error ${e.message.toString()}");
    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
      debugPrint("refreshToken error ${e.toString()}");
    }
  }

  getUserRole(String username) async{
    try{
      const List<String> rolesList = ['Investigator', 'Investigator Assessment Agent', 'SAID Chief', 'Survey Admin', 'Assessment Agent', 'Observer', 'Supervisor' ];

      var userRole = await ApiHelper().getUserRole(username);
      String? matchedRole = userRole.firstWhere(
            (role) => rolesList.contains(role),
        orElse: () => '',
      );
      emit(state.copyWith(userRole: matchedRole));
    }
    on ApiFailure catch(e){
      toast(getCtx()!, e.message.toString(), isError: true);

    } catch (e) {
      toast(getCtx()!, e.toString(), isError: true);
      debugPrint("refreshToken error ${e.toString()}");
    }
  }

  logout() {
    SharedPreferenceHelper().logout();
  }
}

enum Auth { none, loading, authenticated, error }

class AuthState {
  Auth? authState;
  UserData? userData;
  String? userRole;

  AuthState({this.userData, this.authState = Auth.none, this.userRole});

  AuthState copyWith({
    Auth? authState,
    UserData? userData,
    String? userRole
  }) =>
      AuthState(
          authState: authState ?? this.authState,
          userRole: userRole ?? this.userRole,
          userData: userData ?? this.userData);
}
