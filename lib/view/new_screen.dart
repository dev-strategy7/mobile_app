import 'dart:async';
import 'dart:collection';
import 'package:REPAE/service/polygon_manager.dart';
import 'package:REPAE/widgets/logo_wave_loader.dart';
import 'package:REPAE/widgets/map_card_widget.dart';
import 'package:REPAE/widgets/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import '../helper/font_helper.dart';
import '../helper/nav_helper.dart';
import '../widgets/common_sortFilter_widget.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class NewScreen extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<int> tabIndex;
  PolygonManager? polygonManager;
  final bool isActive;
  NewScreen(
      {super.key,
      required this.tabIndex,
      this.polygonManager,
      this.isActive = false,
      required this.scrollController});

  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {
  List<CadastralData> cadastralData = [];

  bool _isLoading = false;
  int fetchedCount = 0;
  List? regions = [];

  bool _loading = false;
  int? _expandedIndex; // Track which tile is expanded
  int _currentTabIndex = 0; // Track current tab

  // Use GlobalKey to force rebuild of ExpansionTiles
  final GlobalKey _listKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.tabIndex.value;
    widget.tabIndex.addListener(_onTabChanged);
  }


  void _onTabChanged() {
    // Force close all expansions when tab changes
    if (mounted && _expandedIndex != null) {
      setState(() {
        _expandedIndex = null;
        _loading = false;
        _currentTabIndex = widget.tabIndex.value;
      });
      // Clear cubit state as well
      context.read<SurveyCubit>().setExpandedIndex(null);
    }
  }

  @override
  void dispose() {
    widget.tabIndex.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onHorizontalScroll(controller) {
    if (getCtx()!.read<SurveyCubit>().state.connectionStatus ==
        ConnectivityStatus.online) {
      if (controller.position.pixels >= controller.position.maxScrollExtent &&
          !_isLoading) {
        _fetchMoreData(controller);
      }
    }
  }

  Future<void> _fetchMoreData(controller) async {
    if (getCtx()!.read<SurveyCubit>().state.connectionStatus ==
        ConnectivityStatus.offline) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    double currentScrollOffset = controller.offset;

    await Future.delayed(const Duration(seconds: 2));
    fetchedCount += 5;
    await getCtx()!
        .read<SurveyCubit>()
        .getCadastralParcelsWithPagination(fetchedCount.toString());

    setState(() {
      _isLoading = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.hasClients) {
        controller.jumpTo(currentScrollOffset);
      }
    });
  }

  Future<void> _fetchData(String region) async {
    try {
      var filters = [
        ["region", "like", region],
        ...(getCtx()?.read<SurveyCubit>().state.currentFilter ?? [])
      ];

      await getCtx()!.read<SurveyCubit>().getCadastralParcels(filters: filters);
    } catch (e) {
      debugPrint("Error fetching data: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _toggleExpansion(int index) async {
    if (_expandedIndex == index) {
      // Collapse current
      setState(() {
        _expandedIndex = null;
        _loading = false;
      });
      context.read<SurveyCubit>().setExpandedIndex(null);
    } else {
      // Expand new and collapse others
      setState(() {
        _expandedIndex = index;
        _loading = true;
      });
      context.read<SurveyCubit>().setExpandedIndex(index);

      // Fetch data for the expanded region
      String? region = getCtx()!
          .read<SurveyCubit>()
          .state
          .municipalitiesRegions?[index]['region'];

      if (region != null) {
        await _fetchData(region);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context, data) {
        if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
          cadastralData.clear();
          for (var parcel in data.cadastralParcel?.data ?? []) {
            cadastralData.add(parcel);
          }
        } else {
          cadastralData.clear();
        }

        if (data.cadState == ProcessState.loading) {
          fetchedCount = 0;
        }

        return Container(
          decoration: BoxDecoration(
            color: ColorHelper.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: Responsive.padding(context,
                                  DeviceType.isMobile(context) ? 2 : 3),
                              vertical: Responsive.padding(context,
                                  DeviceType.isMobile(context) ? 1 : 1.5)),
                          child: CommonSortFilterWidget(filter: []),
                        ),
                        Divider(
                          color: ColorHelper.containerBorder,
                        ),
                        (getCtx()!
                                        .read<SurveyCubit>()
                                        .state
                                        .municipalitiesRegions ??
                                    [])
                                .isNotEmpty
                            ? Expanded(
                                child: ListView.builder(
                                  key: _listKey, // Add key to force rebuild
                                  controller: widget.scrollController,
                                  itemCount: getCtx()!
                                      .read<SurveyCubit>()
                                      .state
                                      .municipalitiesRegions
                                      ?.length,
                                  itemBuilder: (_, index) {
                                    ScrollController localHorizontalController =
                                        ScrollController();
                                    localHorizontalController.addListener(() =>
                                        _onHorizontalScroll(
                                            localHorizontalController));

                                    final currentFilters = getCtx()!
                                        .read<SurveyCubit>()
                                        .state
                                        .currentFilter;
                                    String? region = getCtx()!
                                            .read<SurveyCubit>()
                                            .state
                                            .municipalitiesRegions?[index]
                                        ['region'];

                                    bool shouldShowRegion = true;
                                    if (currentFilters != null) {
                                      for (var filter in currentFilters) {
                                        if (filter[0] == 'region' &&
                                            filter[2] != region) {
                                          shouldShowRegion = false;
                                          break;
                                        }
                                        if (filter[0] == 'municipality') {
                                          final municipality =
                                              filter[2] as String;

                                          final regionMunicipalities = getCtx()!
                                              .read<SurveyCubit>()
                                              .state
                                              .municipalitiesRegions
                                              ?.where((mr) =>
                                                  mr['region'] == region)
                                              .map((mr) => mr['municipality'])
                                              .toList();

                                          if (!(regionMunicipalities
                                                  ?.contains(municipality) ??
                                              false)) {
                                            shouldShowRegion = false;
                                            break;
                                          }
                                        }
                                      }
                                    }

                                    if (!shouldShowRegion) {
                                      return SizedBox.shrink();
                                    }

                                    bool isExpanded = _expandedIndex == index;

                                    return Column(
                                      children: [
                                        // Custom header that looks like ExpansionTile
                                        InkWell(
                                          onTap: () => _toggleExpansion(index),
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                              vertical: 12.0,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: ValueListenableBuilder<
                                                      int>(
                                                    valueListenable:
                                                        widget.tabIndex,
                                                    builder:
                                                        (context, tabIndex, _) {
                                                      final regionCounts = getCtx()
                                                              ?.read<
                                                                  SurveyCubit>()
                                                              .state
                                                              .regionCounts ??
                                                          {};
                                                      final count =
                                                          regionCounts[
                                                                  region] ??
                                                              {};

                                                      String displayCount = '';
                                                      if (tabIndex == 0) {
                                                        displayCount =
                                                            '${count['total'] ?? 0}';
                                                      } else if (tabIndex ==
                                                          1) {
                                                        displayCount =
                                                            '${count['visited'] ?? 0}';
                                                      } else if (tabIndex ==
                                                          2) {
                                                        displayCount =
                                                            '${count['not_visited'] ?? 0}';
                                                      }

                                                      return Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Text(
                                                            region ?? "",
                                                            style: FontHelper
                                                                .bodyStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold),
                                                          ),
                                                          if (regionCounts
                                                              .isNotEmpty)
                                                            Text(
                                                              displayCount,
                                                              style: FontHelper.captionStyle(
                                                                  color: Colors
                                                                      .black,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400),
                                                            ),
                                                        ],
                                                      );
                                                    },
                                                  ),
                                                ),
                                                // Custom expansion arrow
                                                AnimatedRotation(
                                                  turns: isExpanded ? 0.5 : 0.0,
                                                  duration: Duration(
                                                      milliseconds: 200),
                                                  child: Icon(
                                                    Icons.keyboard_arrow_down,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        // Animated expansion content
                                        AnimatedContainer(
                                          duration: Duration(milliseconds: 300),
                                          height: isExpanded
                                              ? Responsive.boxH(
                                                  context,
                                                  DeviceType.isMobile(context)
                                                      ? 44
                                                      : 49)
                                              : 0,
                                          child: isExpanded
                                              ? (_loading &&
                                                      _expandedIndex == index
                                                  ? SizedBox(
                                                      height: Responsive.boxH(
                                                          context,
                                                          DeviceType.isMobile(
                                                                  context)
                                                              ? 44
                                                              : 49),
                                                      child: ListView.builder(
                                                        scrollDirection:
                                                            Axis.horizontal,
                                                        controller:
                                                            ScrollController(),
                                                        itemCount: 10,
                                                        itemBuilder:
                                                            (_, index) =>
                                                                Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                            vertical: Responsive
                                                                .padding(
                                                                    context, 3),
                                                            horizontal:
                                                                Responsive
                                                                    .padding(
                                                                        context,
                                                                        3),
                                                          ),
                                                          child:
                                                              MapCardShimmerWidget(
                                                            width:
                                                                Responsive.boxW(
                                                                    context,
                                                                    55),
                                                            height:
                                                                Responsive.boxH(
                                                                    context,
                                                                    15),
                                                            items: 8,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : SizedBox(
                                                      height: Responsive.boxH(
                                                          context,
                                                          DeviceType.isMobile(
                                                                  context)
                                                              ? 44
                                                              : 49),
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            child: Scrollbar(
                                                              child: ListView
                                                                  .builder(
                                                                scrollDirection:
                                                                    Axis.horizontal,
                                                                controller:
                                                                    localHorizontalController,
                                                                itemCount: _isLoading
                                                                    ? cadastralData
                                                                            .length +
                                                                        2
                                                                    : cadastralData
                                                                        .length,
                                                                itemBuilder:
                                                                    (context,
                                                                        index) {
                                                                  return (index >=
                                                                          cadastralData
                                                                              .length)
                                                                      ? Padding(
                                                                          padding:
                                                                              EdgeInsets.symmetric(
                                                                            vertical:
                                                                                Responsive.padding(context, 3),
                                                                            horizontal:
                                                                                Responsive.padding(context, 3),
                                                                          ),
                                                                          child:
                                                                              MapCardShimmerWidget(
                                                                            width:
                                                                                Responsive.boxW(context, DeviceType.isMobile(context) ? 52 : 48),
                                                                            height:
                                                                                Responsive.boxH(context, 15),
                                                                            items:
                                                                                8,
                                                                          ),
                                                                        )
                                                                      : Container(
                                                                          width: Responsive.boxW(
                                                                              context,
                                                                              55),
                                                                          padding: EdgeInsets.all(Responsive.padding(
                                                                              context,
                                                                              DeviceType.isMobile(context) ? 2 : 1)),
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            borderRadius:
                                                                                BorderRadius.circular(Responsive.boxH(context, 12)),
                                                                          ),
                                                                          alignment:
                                                                              Alignment.center,
                                                                          child:
                                                                              InkWell(
                                                                            onTap:
                                                                                () async {
                                                                              try {
                                                                                await getCtx()?.read<SurveyCubit>().emptyData();
                                                                                var res = await getCtx()?.read<SurveyCubit>().getTemplateData(getCtx()!, cadastralData[index].name);

                                                                                await getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!, cadastralData[index].name);
                                                                                await getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name: cadastralData[index].name);

                                                                                if (res != null) {
                                                                                  openScreen(addSurvey,
                                                                                      args: LinkedHashMap.from({
                                                                                        "data": cadastralData[index],
                                                                                        "polygonManager": widget.polygonManager,
                                                                                      }));
                                                                                  await getCtx()?.read<SurveyCubit>().getCurrentLocation();
                                                                                }
                                                                              } catch (e) {
                                                                                debugPrint("NewScreen error: ${e.toString()}");
                                                                              }
                                                                            },
                                                                            child:
                                                                                MapCardWidget(
                                                                              isVisited:(cadastralData[index].enterpriseIdentificationCount ?? 0) > 0,
                                                                              enterprisesCount:cadastralData[index].enterpriseCount ,
                                                                              text: '${cadastralData[index].name ?? cadastralData[index].cadastralParcel ?? ""} ${cadastralData[index].region != null ? '\n' : ''}${cadastralData[index].region ?? ""} ${(cadastralData[index].municipality != null && cadastralData[index].region != null) ? '-' : ''} ${cadastralData[index].municipality ?? ""} ',
                                                                              section: 'Section : ${cadastralData[index].section ?? ' -'}',
                                                                              lots: 'LOTS : ${cadastralData[index].lots ?? ' -'}',
                                                                              coordinates: LatLng(double.parse((cadastralData[index].latitude ?? '0').toString()), double.parse((cadastralData[index].longitude ?? '0').toString())),
                                                                              ilots: '${tr('Ilots')} : ${(cadastralData[index].ilots?.isNotEmpty ?? false) ? cadastralData[index].ilots : ' -'}',
                                                                              cadastral: cadastralData[index].cadastralParcel ?? ' -',
                                                                              createDate: formatDateTime((cadastralData[index].creation != null) ? DateTime.parse(cadastralData[index].creation ?? "") : DateTime.now()),
                                                                              modifiedDate: formatDateTime((cadastralData[index].modified != null) ? DateTime.parse(cadastralData[index].modified ?? "") : DateTime.now()),
                                                                            ),
                                                                          ),
                                                                        );
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ))
                                              : null,
                                        ),
                                        Divider(
                                          color: ColorHelper.containerBorder,
                                        )
                                      ],
                                    );
                                  },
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
                      ],
                    ),
                    // 🔼 Loader overlay (full screen center)
                    // if (data.getTemplateProcessState == ProcessState.loading)
                    //   Positioned.fill(
                    //     child: IgnorePointer(
                    //       ignoring: true, // So user can still interact with bottom sheet if needed
                    //       child: Container(
                    //         alignment: Alignment.center,
                    //         color: Colors.transparent, // Optional: use Colors.black26 for dim effect
                    //         child: const LogoWaveFillTransparent(),
                    //       ),
                    //     ),
                    //   ),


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
