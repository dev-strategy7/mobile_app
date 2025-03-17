  import 'dart:collection';
  import 'package:connectivity_plus/connectivity_plus.dart';
  import 'package:easy_localization/easy_localization.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_bloc/flutter_bloc.dart';
  import 'package:REPAE/bloc/survey_cubit.dart';
  import 'package:REPAE/helper/color_helper.dart';
  import 'package:REPAE/helper/dependency.dart';
  import 'package:REPAE/helper/responsive_helper.dart';
  import 'package:REPAE/model/cadestral_survey_model.dart';
  import 'package:REPAE/widgets/custom_container_widget.dart';
  import 'package:REPAE/widgets/shimmer.dart';

  import '../bloc/auth_cubit.dart';
  import '../helper/nav_helper.dart';
  import '../service/connectivity_service.dart';

  class NewScreen extends StatefulWidget {
    final ScrollController scrollController;

    const NewScreen({Key? key,  required this.scrollController}) : super(key: key);

    @override
    State<NewScreen> createState() => _NewScreenState();
  }

  class _NewScreenState extends State<NewScreen> {
    List<CadastralData> cadastralData = [];

    bool _isLoading = false;
    int fetchedCount = 0;

    @override
    void initState() {
      super.initState();
      widget.scrollController.addListener(_onScroll);

    }


    void _onScroll() {
      if (getCtx()!.read<SurveyCubit>().state.connectionStatus == ConnectivityStatus.online) {
        if (widget.scrollController.position.pixels >=
            widget.scrollController.position.maxScrollExtent &&
            !_isLoading) {
          _fetchMoreData();
        }
      }
    }
    Future<void> _fetchMoreData() async {
      if (getCtx()!.read<SurveyCubit>().state.connectionStatus == ConnectivityStatus.offline) {
        return; // Do nothing if offline
      }

      setState(() {
        _isLoading = true;
      });

      double currentScrollOffset = widget.scrollController.offset;

      await Future.delayed(const Duration(seconds: 2));
      fetchedCount += 50;
      await getCtx()!
          .read<SurveyCubit>()
          .getCadastralSurveyData(limitStart: fetchedCount.toString());

      setState(() {
        _isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.scrollController.hasClients) {
          widget.scrollController.jumpTo(currentScrollOffset);
        }
      });
    }
    bool checkRole() {
      var authCubit = getCtx()!.read<AuthCubit>();
      if (authCubit.state.userData?.data?.name == "Administrator") return true;
      var roles = authCubit.state.userData?.data?.roles ?? [];
      return roles.any((role) =>
      role.role == "Investigator" ||
          role.role == "Investigator Assessment Agent");
    }

    @override
    Widget build(BuildContext context) {
      return BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            cadastralData.clear();
            for (var parcel in data.cadastralParcel?.data??[]) {
              if (checkRole()) {
                cadastralData.add(parcel);
              }
            }
          } else {
            cadastralData.clear();
          }

          if (data.cadState == ProcessState.loading) {
            fetchedCount = 0;
          }

          return Container(
            // height: 40,
            // padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorHelper.limeGreen,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [

                Container(
                  height: 5,
                  width: 50,
                  margin: const EdgeInsets.only(top:10, bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Expanded(
                  child: data.cadState == ProcessState.loading
                      ? ListView.builder(
                    controller: widget.scrollController,
                    shrinkWrap: true,
                    itemCount: 10,
                    itemBuilder: (_, index) => Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, 4),
                        horizontal: Responsive.padding(context, 5),
                      ),
                      child: CustomShimmerWidget(
                        width: Responsive.boxW(context, 95),
                        height: Responsive.boxW(context, 10),
                      ),
                                        ),
                                      )
                      : Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.padding(context, 6)),
                                child: Text(
                                  "${getCtx()!.read<SurveyCubit>().state.connectionStatus==ConnectivityStatus.online?( getCtx()!.read<SurveyCubit>().state.cadCount??0): getCtx()!.read<SurveyCubit>().state.cadastralParcel?.data?.length} ${tr('cadastralParcel')} ",
                                  style: getTextTheme(context).bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: Responsive.fontSize(context, 3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          cadastralData.isNotEmpty
                              ? Expanded(
                            child: Scrollbar(
                              child: ListView.builder(
                                controller: widget.scrollController,
                                padding: EdgeInsets.symmetric(
                                  vertical:   Responsive.padding(context, 10),
                                  horizontal:
                                  Responsive.padding(context, 5),
                                ),
                                itemCount: cadastralData.length,
                                itemBuilder: (_, index) {
                                  var parcel = cadastralData[index];
                                  var status =
                                  getSurveyStatus(parcel.status ?? "");

                                  return Padding(
                                    padding: EdgeInsets.only(
                                        top: Responsive.padding(context, 4)),
                                    child: InkWell(
                                      onTap: () async {
                                        try {
                                          if(status==SurveyStatus.todo){
                                            await getCtx()
                                                ?.read<SurveyCubit>()
                                                .emptyData();
                                            var res = await getCtx()
                                                ?.read<SurveyCubit>()
                                                .getTemplateData(
                                                getCtx()!, parcel.name);
                                            print(data.list);
                                            var identityRes = await getCtx()
                                                ?.read<SurveyCubit>()
                                                .getIdentificationTemplateData(
                                                getCtx()!, parcel.name);
                                            if (res!=null && identityRes !=null) {
                                              openScreen(addSurvey,
                                                  args: LinkedHashMap.from({
                                                    "data": parcel
                                                  }));
                                              await getCtx()
                                                  ?.read<SurveyCubit>()
                                                  .getCurrentLocation();
                                            }
                                          }
                                          else{
                                            getCtx()!
                                                .read<SurveyCubit>()
                                                .getEnterPriseData(
                                                filter: parcel.name);
                                            openScreen(cadastralPage,
                                                args: LinkedHashMap.from({
                                                  "data": parcel
                                                }));
                                          }

                                        } catch (e) {
                                          debugPrint(
                                              "NewScreen error: ${e.toString()}");
                                        }
                                      },
                                      child: CustomContainerWidget(
                                        text:
                                        '${parcel.name ?? parcel.cadastralParcel ?? ""} ${parcel.region != null ? '\n' : ''}${parcel.region ?? ""} ${(parcel.municipality != null && parcel.region != null) ? '-' : ''} ${parcel.municipality ?? ""} ',
                                        section: 'Section : ${parcel.section ?? ' -'}',
                                        lots: 'LOTS : ${parcel.lots ?? ' -'}',
                                        ilots: '${tr('Ilots')} : ${(parcel.ilots?.isNotEmpty ?? false) ? parcel.ilots : ' -'}',
                                        cadastral: '${tr('cadastral')} : ${parcel.cadastralParcel ?? ' -'}',
                                        createDate: '${tr('creation')} : ${formatDate((parcel.creation != null) ? DateTime.parse(parcel.creation ?? "") : DateTime.now())}',
                                        isCadastral: true,
                                        child: Container(
                                          margin: const EdgeInsets.only(right: 8),
                                          decoration: BoxDecoration(
                                            color: getSurveyStatusColor(status),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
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
                            child: Center(
                              child: Text(
                                tr('noCadastralParcelFound'),
                                textAlign: TextAlign.center,
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                    fontSize: Responsive.fontSize(
                                        context, 3)),
                              ),
                            ),
                          ),
                            Visibility(
                              visible: _isLoading ,
                                child: const Center(child: CircularProgressIndicator())),
                        ],
                      ),
                        Visibility(
                          visible: data.getTemplateProcessState ==
                              ProcessState.loading,
                          child: Container(
                            height: MediaQuery.sizeOf(context).height,
                            width: MediaQuery.sizeOf(context).width,
                            color: Colors.transparent,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  }
