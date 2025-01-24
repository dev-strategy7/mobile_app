import 'dart:collection';
import 'dart:math';

import 'package:REPAE/widgets/common_sortFilter_widget.dart';
import 'package:REPAE/widgets/filter_widget.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';
import 'package:REPAE/widgets/shimmer.dart';

import '../bloc/auth_cubit.dart';
import '../service/connectivity_service.dart';

class NewScreen extends StatefulWidget {
  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {
  List<CadastralData> notCompletedData = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  int fetchedCount = 0;
  bool hasInternet=false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

  }
  checkInternet() async {

    List<ConnectivityResult> connectivityStatus=  await ConnectivityService().getConnectivityStatus();

    if(connectivityStatus.contains(ConnectivityResult.none)){
      hasInternet=false;
    }
    else{
      hasInternet=true;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent &&
        !_isLoading) {
        _fetchMoreData();

    }
  }

  Future<void> _fetchMoreData() async {
    setState(() {
      _isLoading = true;
    });
    double currentScrollOffset = _scrollController.offset;

    // Simulate a delay for fetching data
    await Future.delayed(const Duration(seconds: 2));
    fetchedCount += 50;
    await getCtx()!
        .read<SurveyCubit>()
        .getCadastralSurveyData(limitStart: fetchedCount.toString());
    setState(() {
      _isLoading = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(currentScrollOffset);
      }
    });

    // Restore scroll position

    debugPrint("scrolled data fetched!");
  }
  checkRole(){
    if(getCtx()!.read<AuthCubit>().state.userData?.data?.name=="Administrator")return true;
    var roles= getCtx()!.read<AuthCubit>().state.userData?.data?.roles??[];
    for(var role in roles){
      var userRole=role.role;
      if(userRole=="Investigator" || userRole=="Investigator Assessment Agent" ){
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          checkInternet();
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            notCompletedData.clear();

            // Iterate through the list of cadastral parcels
            for (var parcel in data.cadastralParcel!.data!) {
              var status = getSurveyStatus(parcel.status ?? "");

              // Check if the status is not completed
              if (status == SurveyStatus.todo && checkRole() ) {
                notCompletedData.add(
                    parcel); // No need to use null check as we're in a non-null context
              }
            }
          }
          if ((data.cadastralParcel?.data ?? []).isEmpty) {
            notCompletedData.clear();
          }
          if (data.cadState == ProcessState.loading) {
            fetchedCount = 0;
          }


          return Column(
            children: [
          sortFilter(filter: [["status", "in", ["À faire"]]],connectivityStatus:hasInternet),
          Expanded(
                child: data.cadState == ProcessState.loading
                    ? ListView.builder(
                        shrinkWrap: true,
                        itemCount: 10,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(
                                top: Responsive.padding(context, 4),
                                left: Responsive.padding(context, 5),
                                right: Responsive.padding(context, 5)),
                            child: CustomShimmerWidget(
                                width: Responsive.boxW(context, 95),
                                height: Responsive.boxW(context, 10)),
                          );
                        })
                    : Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            children: [
                        (notCompletedData).isNotEmpty
                                  ? Flexible(
                                      child: Scrollbar(
                                        child: ListView.builder(
                                          controller: ( (getCtx()!.read<SurveyCubit>().state.cadCount??0)>(data.cadastralParcel?.data?.length??0) && hasInternet)?_scrollController:ScrollController(),
                                          padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  Responsive.padding(context, 5)),
                                          itemCount: notCompletedData.length,
                                          shrinkWrap: true,
                                          itemBuilder:
                                              (BuildContext context, int index) {
                                            var status = getSurveyStatus(
                                                ((notCompletedData[index].status ??
                                                        "")
                                                    .toLowerCase()));
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                  top:
                                                      Responsive.padding(context, 4)),
                                              child: InkWell(
                                                onTap: () async {
                                                  try {
                                                    await getCtx()
                                                        ?.read<SurveyCubit>()
                                                        .emptyData();
                                                    var res = await getCtx(context)
                                                        ?.read<SurveyCubit>()
                                                        .getTemplateData(
                                                            getCtx(context)!,
                                                            notCompletedData[index]
                                                                .name);
                                                    if (res) {
                                                      openScreen(addSurvey,
                                                          args: LinkedHashMap.from({
                                                            "data": notCompletedData[
                                                                index]
                                                          }));
                                                      await getCtx(context)
                                                          ?.read<SurveyCubit>().getCurrentLocation();

                                                    }
                                                  } catch (e) {
                                                    debugPrint(
                                                        "new screen error:${e.toString()}");
                                                  }
                                                },
                                                child: CustomContainerWidget(
                                                  text:
                                                      '${notCompletedData[index].name ?? notCompletedData[index].cadastralParcel ?? ""} ${notCompletedData[index].region != null ? '\n' : ''}${notCompletedData[index].region ?? ""} ${(notCompletedData[index].municipality != null && notCompletedData[index].region != null) ? '-' : ''} ${notCompletedData[index].municipality ?? ""} ',
                                                  section:
                                                      'Section : ${notCompletedData[index].section ?? ' -'}',
                                                  lots:
                                                      'LOTS : ${notCompletedData[index].lots ?? ' -'}',
                                                  ilots:
                                                      '${tr('Ilots')} : ${(notCompletedData[index].ilots != null && notCompletedData[index].ilots!.isNotEmpty) ? notCompletedData[index].ilots : ' -'}',
                                                  cadastral:
                                                      '${tr('cadastral')} : ${notCompletedData[index].cadastralParcel ?? ' -'}',
                                                  createDate:
                                                      '${tr('creation')} : ${formatDate((notCompletedData[index].creation != null) ? DateTime.parse(notCompletedData[index].creation ?? "") : DateTime.now())}',
                                                  isCadastral: true,
                                                  child: Container(
                                                    margin: const EdgeInsets.only(
                                                        right: 8),
                                                    decoration: BoxDecoration(
                                                        color: getSurveyStatusColor(
                                                            status),
                                                        borderRadius:
                                                            BorderRadius.circular(5)),
                                                    height: 10,
                                                    width: 10,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    )
                                  : Expanded(
                                      child: SizedBox(
                                        height: MediaQuery.of(context)
                                            .size
                                            .height, // Take full available height
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            // Center vertically
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            // Center horizontally
                                            children: [
                                              Text(
                                                tr('noCadastralParcelFound'),
                                                textAlign: TextAlign
                                                    .center, // Align text in the center
                                                style: getTextTheme(context)
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        fontSize: Responsive.fontSize(
                                                            context,
                                                            3)), // Customize font size if needed
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                              Visibility(
                                  visible: _isLoading,
                                  child: const Center(
                                      child: CircularProgressIndicator())),
                            ],
                          ),
                          Visibility(
                              visible: data.getTemplateProcessState ==
                                  ProcessState.loading,
                              child: Container(
                                  height: MediaQuery.sizeOf(context).height,
                                  width: MediaQuery.sizeOf(context).width,
                                  color: Colors.transparent,
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircularProgressIndicator(),
                                    ],
                                  ))),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
