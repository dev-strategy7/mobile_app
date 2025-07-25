import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/view/map_route_planner_sheet.dart';
import 'package:REPAE/view/path_distance_time.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';

class LocationDetailsSheet extends StatelessWidget {
   final LatLng position;
   Function(LatLng position) onViewCadastralParcelClick;
   Function(LatLng position,String profile) onGetRouteMapClick;
   final CadastralData? cadastralData;
   bool? isRoute;
   String? distance;
   String? duration;

   LocationDetailsSheet({super.key, required this.position,required this.onViewCadastralParcelClick,required this.onGetRouteMapClick,  this.cadastralData,this.isRoute,this.duration,this.distance});

  @override
  Widget build(BuildContext context) {
    bool isVisited=((cadastralData?.enterpriseIdentificationCount ?? 0) > 0 || (cadastralData?.enterpriseCount ?? 0) > 0 || (cadastralData?.isAbsenceOfEconomicActivity?.toLowerCase()=="yes") || (cadastralData?.isAbsenceOfEconomicActivity?.toLowerCase()=="no"));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18,vertical: 5),
      child:

      cadastralData!=null?
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 5,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          isRoute==true?
         Column(
           children: [
             RouteSummaryCard(duration: duration??"", distance: distance??"",profile: getCtx()!.read<SurveyCubit>().state.routesResponses?.metadata?.query.profile,

               onChangeRoute:(profile)=> onGetRouteMapClick(position,profile),
             ),
             Divider()
           ],
         ) :Container(),


          Text('Parcelle cadastrale', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),

          Text(cadastralData?.cadastralParcel??""),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

            children: [
              Container(
                  padding: EdgeInsets.symmetric(
                      horizontal:10,
                      vertical: 10),
                  decoration: BoxDecoration(
                    color: ColorHelper.biege, // Replace with your soft pink/biege
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(isVisited?tr("visited"):tr("toVisit"),style: getTextTheme(context).bodySmall?.copyWith(fontWeight: FontWeight.bold))),
              Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10),
                  decoration: BoxDecoration(
                    color: ColorHelper.cyan, // White background for the second tag
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(("${cadastralData?.enterpriseCount.toString()??"0"} Enterprises"),style: getTextTheme(context).bodySmall?.copyWith(fontWeight: FontWeight.bold))),
            ],
          ),
          Divider(),

          Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(cadastralData?.name??""),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "Section:",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.section,
                                  style: Theme.of(context).textTheme.bodySmall
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "LOTS:",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.lots,
                                  style: Theme.of(context).textTheme.bodySmall
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "ILOTS:",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.ilots,
                                  style: Theme.of(context).textTheme.bodySmall
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "SAID:",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.said,
                                  style: Theme.of(context).textTheme.bodySmall
                              ),
                            ]
                        )
                    )
                  ]
              ),
              Divider(),
              Text.rich(
                  TextSpan(
                      children:[
                        TextSpan(
                            text: "${tr("creation")}: ",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.creation??"")),
                            style: Theme.of(context).textTheme.bodySmall
                        ),
                      ]
                  )
              ),
              Text.rich(
                  TextSpan(
                      children:[
                        TextSpan(
                            text: "${tr("modified")}: ",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.modified ??"")),
                            style: Theme.of(context).textTheme.bodySmall
                        ),
                      ]
                  )
              ),

              Divider(),

              Row(
                children: [
                  Icon(Icons.location_pin,color: ColorHelper.darkGreen,),
                  Text(tr("addressCadastral"),style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              Text(cadastralData?.cadastralParcelAddress??"",style: Theme.of(context).textTheme.bodySmall),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("latitude: ${double.parse(cadastralData?.latitude??"").toStringAsFixed(4)}"),
                  Text("longitude: ${double.parse(cadastralData?.longitude??"").toStringAsFixed(4)}")
                ],
              ),

              Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MyButton(
                    height: 40,
                      gradient: LinearGradient(colors: [ColorHelper.biege,ColorHelper.biege]),
                      borderColor: ColorHelper.text ,
                      onPressed:()=> onViewCadastralParcelClick(position),
                      child: Text("Voir la parcelle cadastrale")),
                  MyButton(
                    height: 40,
                      gradient: LinearGradient(colors: [ColorHelper.darkGreen,ColorHelper.darkGreen]),
                      onPressed:()=> onGetRouteMapClick(position,"driving-car"),
                      child: Row(
                        children: [
                          Icon(Icons.turn_slight_right,color: Colors.white,),
                          Text("S'y rendre",style: getTextTheme(context).bodySmall?.copyWith(color:Colors.white),),
                        ],
                      )
                  ),
                ],
              ),
            ],
          ),
        ],
      ):SizedBox.shrink(),
    );
  }
}
