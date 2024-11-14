import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/db_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/model/enterprise_data_model.dart';

bool isSyncInProgress = false;

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<List<ConnectivityResult>> _connectivityController =
      StreamController<List<ConnectivityResult>>.broadcast();

  // Stream to listen for connectivity changes
  Stream<List<ConnectivityResult>> get connectivityStream =>
      _connectivityController.stream;

  ConnectivityService() {
    // Initialize by checking the current connectivity status
    _initConnectivity();

    // Listen for connectivity changes and trigger sync only when internet is restored
    _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> result) async {
      if (!result.contains(ConnectivityResult.none) && !isSyncInProgress) {
        // When internet is back, sync offline data if no sync is in progress
        await _syncOfflineData(); // Trigger the sync
      }
      _connectivityController
          .add(result); // Emit the current connectivity result
    });
  }

  // Get the initial connectivity status
  Future<void> _initConnectivity() async {
    List<ConnectivityResult> result;
    try {
      result = await _connectivity.checkConnectivity();
    } catch (e) {
      result = [ConnectivityResult.none]; // Default to no connectivity
    }
    _connectivityController.add(result); // Emit the initial connectivity result
  }

  // Check current connectivity status (returns ConnectivityResult)
  Future<List<ConnectivityResult>> getConnectivityStatus() async {
    return await _connectivity.checkConnectivity();
  }

  // Sync offline data when internet becomes available
  Future<void> _syncOfflineData() async {
    if (isSyncInProgress) {
      return; // Prevent multiple syncs if one is already in progress
    }

    isSyncInProgress =
        true; // Set sync flag to true to indicate sync is in progress

    try {
      Map<dynamic,dynamic> enterpriseData =
          await DbHelper().getEnterpriseList();
      if (enterpriseData.isNotEmpty) {
        enterpriseData.forEach((key, enterprises) {
          enterprises.asMap().forEach((index, enterprise) async {
            print("Key: $key, Index: $index, EnterPrise: $enterprise, cadname:$enterprise['cadastral_parent']");
            if (enterprise['name'] == null) {
              getCtx()
                  ?.read<SurveyCubit>()
                  .saveEnterpriseToServer(key, index, enterprise);
            }else{
              if(enterprise['isModified']==true){
                await getCtx()?.read<SurveyCubit>().updateEnterprise(enterprise, enterprise['name'],cadName:enterprise['cadastralParent'],index: index);
                toast(getCtx()!,tr("updatedEnterpriseSuccessfully"));

              }
            }
            // You can now access both `index` and `enterprise` here
          });
        });
      }
      var data = await DbHelper().getSurveyData();

      if (data.isNotEmpty) {
        toast(getCtx()!, tr("dataSync"), isError: false);

        for (var entry in data) {
          var index = data.indexOf(entry);
          await getCtx()!.read<SurveyCubit>().uploadSurveyDataToServer(
              entry.data, entry.cadName, entry.status,
              isToastNeed: false, removeIndex: index);
        }

        toast(getCtx()!, tr("syncCompleted"), isError: false);
      }
    } catch (e) {
      debugPrint("Error syncing $e");
      // toast(getCtx()!, "Error syncing data", isError: true);
    } finally {
      isSyncInProgress = false; // Reset the sync flag
    }
  }

  // Dispose method to close the stream controller
  void dispose() {
    _connectivityController.close();
  }
}
