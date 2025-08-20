import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';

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
      _updateConnectivity(result);

      if (!result.contains(ConnectivityResult.none) && !isSyncInProgress) {
        // When internet is back, sync offline data if no sync is in progress
        await _syncOfflineData(); // Trigger the sync
      }

      _connectivityController
          .add(result); // Emit the current connectivity result
    });
  }
  void _updateConnectivity(List<ConnectivityResult> result) async {
    if (result.contains(ConnectivityResult.none)) {
      await getCtx()!
          .read<SurveyCubit>()
          .connectionChanged(ConnectivityStatus.offline);
    } else {
      await getCtx()!
          .read<SurveyCubit>()
          .connectionChanged(ConnectivityStatus.online);
    }
  }

  // Get the initial connectivity status
  Future<void> _initConnectivity() async {
    List<ConnectivityResult> result;
    try {
      result = await _connectivity.checkConnectivity();
      _updateConnectivity(result);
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
    isSyncInProgress = true;
    // await getCtx()!.read<SurveyCubit>().disableScreen(ProcessState.loading);
    // Set sync flag to true to indicate sync is in progress
    try {
      Map<dynamic, dynamic> enterpriseData =
          await DbHelper().getEnterpriseList();

      Map<dynamic, dynamic> identityEnterpriseData =
          await DbHelper().getIdentityEnterprise();

      List<dynamic> absentOfEconomicActivityParcels=await DbHelper().getAllAbsentOfEconomicActivity();
      print(absentOfEconomicActivityParcels);

      if(absentOfEconomicActivityParcels.isNotEmpty){
        for(var item in absentOfEconomicActivityParcels){
          var res=await getCtx()?.read<SurveyCubit>().updateAbsentOfActivityToServer(item);
          if(res!=null){
            await DbHelper().deleteAbsentOfEconomicActivity(res['name']);
          }

        }
      }
      if (identityEnterpriseData.isNotEmpty) {
        for (var key in identityEnterpriseData.keys) {
          var enterprises = identityEnterpriseData[key];
          for (var index = 0; index < enterprises.length; index++) {
            var enterprise = enterprises[index];
            if (enterprise['detail']['name'] == null) {
              await getCtx()
                  ?.read<SurveyCubit>()
                  .saveIdentityEnterpriseToServer(key, index, enterprise);
            }
          }
        }
      }
      if (enterpriseData.isNotEmpty) {
        for (var key in enterpriseData.keys) {
          var enterprises = enterpriseData[key];
          for (var index = 0; index < enterprises.length; index++) {
            var enterprise = enterprises[index];
            print(
                "Key: $key, Index: $index, EnterPrise: $enterprise, cadname: ${enterprise['cadastral_parent']}");

            if (enterprise['detail']['name'] == null) {
              await getCtx()
                  ?.read<SurveyCubit>()
                  .saveEnterpriseToServer(key, index, enterprise);
            } else {
              if (enterprise['detail']['isModified'] == true) {
                var res = await getCtx()?.read<SurveyCubit>().updateEnterprise(
                      enterprise,
                      enterprise['detail']['name'],
                      cadName: enterprise['detail']['cadastral_parent'],
                    );
                if (res == null) {
                  toast(getCtx()!,
                      "${enterprise['detail']['name_or_business_name']} ${tr("failedToUpdate")}");
                }
              }
            }
          }
        }
      }
      // var data = await DbHelper().getSurveyData();

      // if (data.isNotEmpty) {
      //   toast(getCtx()!, tr("dataSync"), isError: false);
      //
      //   for (var entry in data) {
      //     var index = data.indexOf(entry);
      //     await getCtx()!.read<SurveyCubit>().uploadSurveyDataToServer(
      //         entry.data, entry.cadName, entry.status,
      //         isToastNeed: false, removeIndex: index);
      //   }
      //
      //   toast(getCtx()!, tr("syncCompleted"), isError: false);
      // }
    } catch (e) {
      debugPrint("Error syncing $e");
      // toast(getCtx()!, "Error syncing data", isError: true);
    } finally {
      await getCtx()!.read<SurveyCubit>().disableScreen(ProcessState.none);

      isSyncInProgress = false; // Reset the sync flag
    }
  }

  // Dispose method to close the stream controller
  void dispose() {
    _connectivityController.close();
  }
}
