  import 'dart:async';
import 'dart:collection';
import 'dart:convert';
  import 'package:REPAE/widgets/map_card_widget.dart';
import 'package:easy_localization/easy_localization.dart';
  import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
  import 'package:flutter_bloc/flutter_bloc.dart';
  import 'package:REPAE/bloc/survey_cubit.dart';
  import 'package:REPAE/helper/color_helper.dart';
  import 'package:REPAE/helper/dependency.dart';
  import 'package:REPAE/helper/responsive_helper.dart';
  import 'package:REPAE/model/cadestral_survey_model.dart';
  import 'package:REPAE/widgets/custom_container_widget.dart';
  import 'package:REPAE/widgets/shimmer.dart';
import 'package:http/http.dart';

  import '../bloc/auth_cubit.dart';
  import '../helper/font_helper.dart';
import '../helper/nav_helper.dart';
import '../widgets/common_sortFilter_widget.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

  class NewScreen extends StatefulWidget {
    final ScrollController scrollController;
    final int tabIndex;
    final bool isActive;
    const NewScreen({super.key,  this.tabIndex = 0,
      this.isActive = false, required this.scrollController});

    @override
    State<NewScreen> createState() => _NewScreenState();
  }

  class _NewScreenState extends State<NewScreen> {
    List<CadastralData> cadastralData = [];

    bool _isLoading = false;
    int fetchedCount = 0;
    List? regions=[];

    bool _loading = false;
    int? _expandedIndex; // Track the expanded tile's index

    @override
    @override
    void initState() {
      super.initState();

      showData();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(Duration(milliseconds: 3000), () {
          final surveyCubit = getCtx()!.read<SurveyCubit>();
          final municipalitiesRegions = surveyCubit.state.municipalitiesRegions;

          municipalitiesRegions?.forEach((item) {
            var queryParameters = {
              'doctype': 'Cadastral Parcel',
              'fields': jsonEncode(['*']),
              'filters': jsonEncode([
                ["region", "=", item['region']],
                ...surveyCubit.state.currentFilter?.where((filter) {
                  return filter is List && filter.isNotEmpty && filter[0] == "_seen";
                }) ?? [],
              ]),
            };

            surveyCubit.getRegionCount(params: queryParameters);
          });
        });
      });

    }

    @override
    void dispose() {
      super.dispose();
    }

 showData()async{
   await getCtx()!.read<SurveyCubit>().getMunicipalitiesRegion();

 }

    void _onHorizontalScroll( controller) {
      if (getCtx()!.read<SurveyCubit>().state.connectionStatus == ConnectivityStatus.online) {
        if (controller.position.pixels >=
            controller.position.maxScrollExtent &&
            !_isLoading) {
          _fetchMoreData(controller);
        }
      }
    }
    Future<void> _fetchMoreData(controller) async {
      if (getCtx()!.read<SurveyCubit>().state.connectionStatus == ConnectivityStatus.offline) {
        return; // Do nothing if offline
      }

      setState(() {
        _isLoading = true;
      });

      double currentScrollOffset = controller.offset;

      await Future.delayed(const Duration(seconds: 2));
      fetchedCount += 5;
      await getCtx()!
          .read<SurveyCubit>()
          .getCadastralSurveyData(limitStart: fetchedCount.toString());

      setState(() {
        _isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.hasClients) {
          controller.jumpTo(currentScrollOffset);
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
    Future<void> _fetchData(String region) async {
      try {
        var queryParameters = {
          'fields': jsonEncode(['*']),
          'filters': jsonEncode([["region", "like", region], ...(getCtx()?.read<SurveyCubit>().state.currentFilter ?? [])]),
          'limit_start': '0',
          'limit_page_length':'5',
          'order_by':'creation desc',
        };
        await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(params: queryParameters);
      } catch (e) {
        debugPrint("Error fetching data: ${e.toString()}");
      } finally {
        setState(() {
          _loading = false;
        });
      }
    }
    @override
    Widget build(BuildContext context) {




      return BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {

          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            cadastralData.clear();
            for (var parcel in data.cadastralParcel?.data??[]) {
                cadastralData.add(parcel);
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
              color: ColorHelper.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [

                Expanded(
                  child:
                  Stack(
                    alignment: Alignment.center,
                    children: [

                      Column(
                       children: [
                         Padding(
                           padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, DeviceType.isMobile(context)?2:3),vertical: Responsive.padding(context,DeviceType.isMobile(context)? 1:1.5)),
                           child: CommonSortFilterWidget(  filter: []),
                         ),
                         Divider(color: ColorHelper.containerBorder,),
                         (getCtx()!.read<SurveyCubit>().state.municipalitiesRegions??[]).isNotEmpty
                             ? Expanded(
                                 child: ListView.builder(
                                   controller: widget.scrollController,
                                   padding: EdgeInsets.symmetric(
                                     vertical: Responsive.padding(context, 10),
                                     horizontal: Responsive.padding(context, 5),
                                   ),
                                   itemCount: getCtx()!.read<SurveyCubit>().state.municipalitiesRegions?.length,
                                   itemBuilder: (_, index) {

                                     ScrollController localHorizontalController = ScrollController();
                                     localHorizontalController.addListener(() => _onHorizontalScroll(localHorizontalController));

                                     // Get current filters
                                     final currentFilters = getCtx()!.read<SurveyCubit>().state.currentFilter;
                                     final region = getCtx()!.read<SurveyCubit>().state.municipalitiesRegions?[index]['region'];
                                     // Check if this region should be shown based on filters
                                     bool shouldShowRegion = true;
                                     if (currentFilters != null) {
                                       for (var filter in currentFilters) {
                                         if (filter[0] == 'region' && filter[2] != region) {
                                           shouldShowRegion = false;
                                           break;
                                         }
                                         if (filter[0] == 'municipality') {
                                           final municipality = filter[2] as String;

                                           final regionMunicipalities = getCtx()!
                                               .read<SurveyCubit>()
                                               .state
                                               .municipalitiesRegions
                                               ?.where((mr) => mr['region'] == region)
                                               .map((mr) => mr['municipality'])
                                               .toList();

                                           if (!(regionMunicipalities?.contains(municipality) ?? false)) {
                                             shouldShowRegion = false;
                                             break;
                                           }
                                         }

                                       }
                                     }

                                     if (!shouldShowRegion) {
                                       return SizedBox.shrink();
                                     }

                                     return Column(
                                       children: [
                                         Theme(
                                           data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                                           child: ExpansionTile(
                                             tilePadding: EdgeInsets.zero,
                                             childrenPadding: EdgeInsets.zero,
                                             key:ValueKey(region),
                                             title: Row(
                                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                               children: [
                                                 Text(
                                                   region,
                                                   style: FontHelper.heading3Style(color: Colors.black),
                                                 ),
                                                 Text(
                                                   '${(getCtx()!.read<SurveyCubit>().state.regionCounts != null && index < getCtx()!.read<SurveyCubit>().state.regionCounts!.length)
                                                       ? getCtx()!.read<SurveyCubit>().state.regionCounts![index]
                                                       : 0}',
                                                   style: FontHelper.bodyStyle(color: Colors.black),
                                                 ),
                                               ],
                                             ),
                                             initiallyExpanded: _expandedIndex == index,
                                             onExpansionChanged: (expanded) async {
                                               setState(() {
                                                 _expandedIndex = expanded ? index : null;
                                                 _loading = expanded;
                                               });
                                               if (expanded) {
                                                 try {
                                                   await _fetchData(region);
                                                 } catch (e) {
                                                   debugPrint("Error fetching data: ${e.toString()}");
                                                 }
                                               }
                                             },
                                             children: [
                                               _loading && _expandedIndex == index
                                                   ? ListView.builder(
                                                 shrinkWrap: true,
                                                 physics: NeverScrollableScrollPhysics(),
                                                 itemCount: 3,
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
                                                 : SizedBox(
                                                     height: Responsive.boxH(context, DeviceType.isMobile(context)?25:30),
                                                     child: Row(
                                                       children: [
                                                         Expanded(
                                                           child: Scrollbar(
                                                             child: ListView.builder(
                                                               scrollDirection: Axis.horizontal,
                                                               controller: localHorizontalController,
                                                               itemCount: cadastralData.length,
                                                               itemBuilder: (context, index) {
                                                                 return Container(
                                                                   width: Responsive.boxW(context, 65),

                                                                   padding:  EdgeInsets.all(Responsive.padding(context, DeviceType.isMobile(context)?2:1)),
                                                                   decoration: BoxDecoration(
                                                                     borderRadius: BorderRadius.circular(Responsive.boxH(context, 12)),
                                                                   ),
                                                                   alignment: Alignment.center,
                                                                   child: InkWell(
                                                                     onTap: () async {
                                                                       try {
                                                                         await getCtx()?.read<SurveyCubit>().emptyData();
                                                                         var res = await getCtx()?.read<SurveyCubit>().getTemplateData(
                                                                             getCtx()!, cadastralData[index].name);

                                                                         await getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(
                                                                             getCtx()!, cadastralData[index].name);
                                                                         await getCtx()!.read<SurveyCubit>().getEnterpriseMapData(
                                                                             name: cadastralData[index].name);

                                                                         if (res != null) {
                                                                           openScreen(addSurvey,
                                                                               args: LinkedHashMap.from({
                                                                                 "data": cadastralData[index]
                                                                               }));
                                                                           await getCtx()?.read<SurveyCubit>().getCurrentLocation();
                                                                         }
                                                                       } catch (e) {
                                                                         debugPrint("NewScreen error: ${e.toString()}");
                                                                       }
                                                                     },
                                                                     child: MapCardWidget(
                                                                       text: '${cadastralData[index].name ?? cadastralData[index].cadastralParcel ?? ""} ${cadastralData[index].region != null ? '\n' : ''}${cadastralData[index].region ?? ""} ${(cadastralData[index].municipality != null && cadastralData[index].region != null) ? '-' : ''} ${cadastralData[index].municipality ?? ""} ',
                                                                       section: 'Section : ${cadastralData[index].section ?? ' -'}',
                                                                       lots: 'LOTS : ${cadastralData[index].lots ?? ' -'}',
                                                                       ilots: '${tr('Ilots')} : ${(cadastralData[index].ilots?.isNotEmpty ?? false) ? cadastralData[index].ilots : ' -'}',
                                                                       cadastral: '${tr('cadastral')} : ${cadastralData[index].cadastralParcel ?? ' -'}',
                                                                       createDate: '${tr('creation')} : ${formatDate((cadastralData[index].creation != null) ? DateTime.parse(cadastralData[index].creation ?? "") : DateTime.now())}',
                                                                     ),
                                                                   ),
                                                                 );
                                                               },
                                                             ),
                                                           ),
                                                         ),
                                                         Visibility(
                                                           visible: _isLoading,
                                                           child: const Center(child: CircularProgressIndicator()),
                                                         ),
                                                       ],
                                                     ),
                                                   ),
                                               // if (index < (getCtx()!.read<SurveyCubit>().state.municipalitiesRegions?.length ?? 0) - 1)
                                               //   const Divider(
                                               //     thickness: 1,
                                               //     color: ColorHelper.containerBorder,
                                               //     height: 1,
                                               //   ),
                                             ],
                                           ),
                                         ),
                                         Divider( color: ColorHelper.containerBorder,)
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
                                         ?.copyWith(fontSize: Responsive.fontSize(context, 3)),
                                   ),
                                 ),
                               ),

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




    // Add helper function to check if a point is inside a polygon
    bool _isPointInPolygon(List<LatLng> polygon, double lat, double lon) {
      bool isInside = false;
      int j = polygon.length - 1;
      
      for (int i = 0; i < polygon.length; i++) {
        if (((polygon[i].latitude > lat) != (polygon[j].latitude > lat)) &&
            (lon < (polygon[j].longitude - polygon[i].longitude) * (lat - polygon[i].latitude) /
                    (polygon[j].latitude - polygon[i].latitude) +
                polygon[i].longitude)) {
          isInside = !isInside;
        }
        j = i;
      }
      return isInside;
    }

    // Find matching polygon for parcel coordinates
    List<Polygon>? _findMatchingPolygons(double lat, double lon) {
      final geopolygons = getCtx()!.read<SurveyCubit>().state.geoPolygons;
      if (geopolygons == null) return null;

      for (var polygon in geopolygons) {
        if (polygon.points is List<LatLng> && 
            _isPointInPolygon(polygon.points as List<LatLng>, lat, lon)) {
          return [polygon];
        }
      }
      return null;
    }
  }
