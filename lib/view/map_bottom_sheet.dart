import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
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
import '../helper/font_helper.dart';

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
    bool isVisited=((cadastralData?.enterpriseIdentificationCount ?? 0) > 0 || (cadastralData?.enterpriseCount ?? 0) > 0 || (cadastralData?.isAbsenceOfEconomicActivity?.toLowerCase()=="yes"));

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


          Text('Parcelle cadastrale', style: DeviceType.isMobile(context)?FontHelper.bodyStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.captionStyle(color:Colors.black,fontWeight: FontWeight.bold)),

          Text(cadastralData?.cadastralParcel??"",style: DeviceType.isMobile(context)?FontHelper.captionStyle(color: Colors.black):FontHelper.smallStyle(color:Colors.black)),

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
                  child: Text(isVisited?tr("visited"):tr("toVisit"),style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold))),
            (  cadastralData?.isAbsenceOfEconomicActivity=="Yes" || cadastralData?.isAbsenceOfEconomicActivity=="Oui")?
            Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10),
                decoration: BoxDecoration(
                  color: ColorHelper.cyan, // White background for the second tag
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("Absence d’activité économique",style:DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold))):
            Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10),
                  decoration: BoxDecoration(
                    color: ColorHelper.cyan, // White background for the second tag
                    borderRadius: BorderRadius.circular(8),
                  ),
              child: Text(
                '${(cadastralData?.enterpriseCount ?? 0) + (cadastralData?.enterpriseIdentificationCount ?? 0)} Enterprise(s)',
                style: DeviceType.isMobile(context)
                    ? FontHelper.smallStyle(color: Colors.black, fontWeight: FontWeight.bold)
                    : FontHelper.extraSmallStyle(fontWeight: FontWeight.bold),
              ))],
          ),
          Divider(),

          Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                padding:  EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.biege,ColorHelper.biege]),
                        borderColor: ColorHelper.text ,
                        onPressed:()=> onViewCadastralParcelClick(position),
                        child: Text("Voir la parcelle cadastrale",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())),
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.darkGreen,ColorHelper.darkGreen]),
                        onPressed:()=> onGetRouteMapClick(position,"driving-car"),
                        child: Row(
                          children: [
                            Icon(Icons.turn_slight_right,color: Colors.white,),
                            Text("S'y rendre",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.white):FontHelper.extraSmallStyle(color: Colors.white)),
                          ],
                        )
                    ),
                    MyButton(
                        height: DeviceType.isMobile(context)?40:49,
                        gradient: LinearGradient(colors: [ColorHelper.biege,ColorHelper.biege]),
                        borderColor: ColorHelper.text ,
                        onPressed:() async {
                          double selectedValue = 0;

                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                            ),
                            builder: (context) {
                              return StatefulBuilder(
                                builder: (context, setState) {
                                  return Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [

                                        Text(
                                          "Diviser la parcelle cadastrale en : ${selectedValue.toStringAsFixed(0)}",
                                          style: FontHelper.bodyStyle(
                                              color: Colors.black, fontWeight: FontWeight.bold),
                                        ),
                                        Slider(
                                          activeColor:  Colors.orange,
                                          value: selectedValue,
                                          min: 0,
                                          max: 10,
                                          divisions: 10,
                                          label: selectedValue.toStringAsFixed(0),
                                          onChanged: (v) => setState(() => selectedValue = v),
                                        ),

                                        SizedBox(height: 20),

                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: ColorHelper.darkGreen,
                                              minimumSize: Size(double.infinity, 45)),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            print("Selected split value: $selectedValue");
                                            // If needed, pass this value to a callback
                                          },
                                          child: Text("Soumettre", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        ),

                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        child: Text("Diviser",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())),
                  ],
                ),
              ),
              Divider(),

              Text(cadastralData?.name??"",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "Section : ",
                                  style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.section,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "LOTS : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.lots,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ]
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "ILOTS : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.ilots,
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                              ),
                            ] 
                        )
                    ),
                    Text.rich(
                        TextSpan(
                            children:[
                              TextSpan(
                                  text: "SAID : ",
                                  style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                  text: cadastralData?.said,
                                  style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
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
                            text: "${tr("creation")} : ",
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.creation??"")),
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                        ),
                      ]
                  )
              ),
              Text.rich(
                  TextSpan(
                      children:[
                        TextSpan(
                            text: "${tr("modified")} : ",
                            style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)
                        ),
                        TextSpan(
                            text: formatDateTime(DateTime.parse(cadastralData?.modified ??"")),
                            style:DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()
                        ),
                      ]
                  )
              ),

              Divider(),

              Row(
                children: [
                  Icon(Icons.location_pin,color: ColorHelper.darkGreen,),
                  Text(tr("addressCadastral"),style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold):FontHelper.extraSmallStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              Text(cadastralData?.cadastralParcelAddress??"",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("latitude : ${double.parse(cadastralData?.latitude??"").toStringAsFixed(4)}",style: DeviceType.isMobile(context)?FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle()),
                  Text("longitude : ${double.parse(cadastralData?.longitude??"").toStringAsFixed(4)}",style: DeviceType.isMobile(context)? FontHelper.smallStyle(color: Colors.black):FontHelper.extraSmallStyle())
                ],
              ),

              Divider(),

            ],
          ),
        ],
      ):SizedBox.shrink(),
    );
  }
}
