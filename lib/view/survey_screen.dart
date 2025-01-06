import 'dart:collection';
import 'dart:core';

import 'package:REPAE/widgets/common_sortFilter_widget.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';
import 'package:REPAE/widgets/shimmer.dart';

import '../service/connectivity_service.dart';


class SurveyScreen extends StatefulWidget {
  SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  List<CadastralData> completedData = [];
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

    print("scrolled data fetched!");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          checkInternet();
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            completedData.clear();

            for (int i = 0;
                i < (data.cadastralParcel?.data!.length ?? 0);
                i++) {
              var status = getSurveyStatus(
                  (data.cadastralParcel?.data![i].status ?? "").toLowerCase());
              if (status == SurveyStatus.completed) {
                completedData
                    .add(data.cadastralParcel?.data![i] ?? CadastralData());
              }
            }
          }
          if ((data.cadastralParcel?.data ?? []).isEmpty) {
            completedData.clear();
          }
          if (data.cadState == ProcessState.loading) {
            fetchedCount = 0;
          }

          return Column(
            children: [
              sortFilter(filter: [["status", "in", ["complété"]]],connectivityStatus:hasInternet),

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
                    : Stack(children: [
                        Column(
                          children: [
                            (completedData).isNotEmpty
                                ? Flexible(
                                    child: Scrollbar(
                                      child: ListView.builder(
                                        controller:(( getCtx()!.read<SurveyCubit>().state.cadCount??0) > (data.cadastralParcel?.data?.length??0) && hasInternet) ? _scrollController:ScrollController(),
                                        padding: EdgeInsets.symmetric(
                                            horizontal:
                                                Responsive.padding(context, 5)),
                                        itemCount: completedData.isNotEmpty
                                            ? completedData.length
                                            : 1,
                                        shrinkWrap: true,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                                top: Responsive.padding(context, 4)),
                                            child: InkWell(
                                                onTap: () {
                                                  getCtx()!
                                                      .read<SurveyCubit>()
                                                      .getEnterPriseData(
                                                          filter: completedData[index]
                                                              .name);
                                                  openScreen(cadastralPage,
                                                      args: LinkedHashMap.from({
                                                        "data": completedData[index]
                                                      }));
                                                },
                                                child: CustomContainerWidget(
                                                  text:
                                                      '${completedData[index].name ?? ""} ${completedData[index].region != null ? '\n' : ''}${completedData[index].region ?? ""} ${(completedData[index].municipality != null && completedData[index].region != null) ? '-' : ''} ${completedData[index].municipality ?? ""}',
                                                  section:
                                                      'Section : ${completedData[index].section ?? ' -'}',
                                                  lots:
                                                      'LOTS : ${completedData[index].lots ?? ' -'}',
                                                  ilots:
                                                      '${tr('Ilots')} : ${completedData[index].ilots ?? ' -'}',
                                                  cadastral:
                                                      '${tr('cadastral')} : ${completedData[index].cadastralParcel ?? ' -'}',
                                                  createDate:
                                                      '${tr('creation')} : ${formatDate((completedData[index].creation != null) ? DateTime.parse(completedData[index].creation ?? "") : DateTime.now())}',
                                                  isCadastral: true,
                                                )),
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
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          // Center vertically
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          // Center horizontally
                                          children: [
                                            Text(
                                              tr('no_completed_data'),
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
                                child:
                                const Center(child: CircularProgressIndicator())),
                          ],
                        ),
                      ]),
              ),
            ],
          );
        },
      ),
    );
  }
}
