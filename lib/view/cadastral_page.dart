import 'dart:collection';
import 'dart:math';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../model/cadestral_survey_model.dart';


class CadastralPage extends StatelessWidget {
  EnterPrise enterPrise = EnterPrise();
  String? cacheDirectory;
  Polygon? selectedPolygon;
  CadastralData cadastralData = CadastralData();
  String? status ;

  CadastralPage(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if(args.containsKey('data')){
        enterPrise=args['data'];
      }
      if(args.containsKey('cadastralData')){
        cadastralData=args['cadastralData'];
      }
    if(args.containsKey('status')){
      status=args['status'];

      }

    }
  }

  @override
  Widget build(BuildContext context) {
    List<Polygon> geoPolygons = getCtx()!.read<SurveyCubit>().state.geoPolygons;
    LatLng userLocation =
        (getCtx()!.read<SurveyCubit>().state.currentLocation) ?? const LatLng(0, 0);
    return SafeArea(
      bottom: true,
      top:false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(cadastralData.cadastralParcel??"",style:FontHelper.bodyStyle(color: Colors.black)),
          centerTitle: true,
        ),
        body: (enterPrise.toJson().isNotEmpty)?
                  SingleChildScrollView(
                   child:  Column(
                        children: [
                          Padding(
                            padding:  EdgeInsets.all(Responsive.padding(context, 2)),
                            child: Text(
                                enterPrise.nameOrBusinessName??"",
                                style: FontHelper.titleStyle(color: Colors.black)
                            ),
                          ),
                          Padding(
                            padding:  EdgeInsets.all(Responsive.padding(context, 2)),
                            child: Text(
                                enterPrise.name??"",
                                style: FontHelper.captionStyle(color: Colors.black,fontWeight: FontWeight.bold)
                            ),
                          ),
                          Stack(
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.3,
                                child: StreamBuilder<Position>(
                                    stream: getCtx()!.read<SurveyCubit>().state.currentPosition,
                                    builder: (context, snapshot) {
                                      final Position? position =
                                      snapshot.hasData
                                          ? snapshot.data
                                          : null;
                                      if (!snapshot.hasData) {
                                        // toast(context, 'Location not available');
                                      } else {}
                                      return FlutterMap(
                                        options: MapOptions(
                                          initialCenter: LatLng(
                                            double.parse((cadastralData
                                                .latitude ??
                                                '0')
                                                .toString()),
                                            double.parse((cadastralData
                                                .longitude ??
                                                '0')
                                                .toString()),
                                          ),
                                          interactionOptions:
                                          const InteractionOptions(
                                              flags: InteractiveFlag.none),
                                          initialZoom: 20,
                                          keepAlive: true,
                                          minZoom: 2,
                                        ),
                                        children: [
                                          TileLayer(
                                            urlTemplate:
                                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                            userAgentPackageName:
                                            'com.example.app',
                                            tileProvider: CachedTileProvider(
                                              store: HiveCacheStore(
                                                cacheDirectory,
                                              ), // Cache duration (optional)
                                            ),
                                          ),
                                          PolygonLayer(
                                            polygons: geoPolygons.map((polygon) {
                                              if (polygon == selectedPolygon) {
                                                return Polygon(
                                                  points: polygon.points,
                                                  label: polygon.label,
                                                  color: Colors.blue.withValues(alpha: 0.7),
                                                  borderColor: Colors.black,
                                                  borderStrokeWidth: 2,
                                                );
                                              }
                                              return polygon;
                                            }).toList(),
                                          ),
                                          MarkerLayer(
                                            markers: [
                                              ...(getCtx()!.read<SurveyCubit>().state.cadastralMapEnterpriseData?.message ?? []).map((element) {
                                                var status = getSurveyStatus(
                                                    element.status ?? "");
                                                Random random = Random();

                                                double baseLat =
                                                    double.tryParse(element
                                                        .cadastralParentDetails?[0]
                                                        .latitude ??
                                                        '0') ??
                                                        0.0;
                                                double baseLon =
                                                    double.tryParse(element
                                                        .cadastralParentDetails?[0]
                                                        .longitude ??
                                                        '0') ??
                                                        0.0;

                                                double latOffset =
                                                    (random.nextDouble() -
                                                        0.5) *
                                                        0.000180; // ±5 meters
                                                double lonOffset =
                                                    (random.nextDouble() -
                                                        0.5) *
                                                        0.000180; // ±5 meters

                                                return Marker(
                                                  point: LatLng(
                                                      baseLat + latOffset,
                                                      baseLon + lonOffset),
                                                  child: CircleAvatar(
                                                    backgroundColor: Colors.transparent,
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color:
                                                        getSurveyStatusColor(
                                                            status),
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(10),
                                                        border: Border.all(color: (status==SurveyStatus.supervisorRejected||status==SurveyStatus.saidCheifRejected)?Colors.red:Colors.white, width: 3), // Thin white border

                                                      ),
                                                      height: Responsive.padding(context, 4),
                                                      width: Responsive.padding(context, 4),
                                                    ),
                                                  ),
                                                );
                                              }),
                                              Marker(
                                                point: LatLng(
                                                  double.parse((position
                                                      ?.latitude ??
                                                      userLocation.latitude)
                                                      .toString()),
                                                  double.parse(
                                                      (position?.longitude ??
                                                          userLocation
                                                              .longitude)
                                                          .toString()),
                                                ),
                                                child: const Icon(
                                                    Icons.location_pin,
                                                    color: Colors.red),
                                              ),
                                            ],
                                          )
                                        ],
                                      );
                                    }),
                              ),
                              Padding(
                                padding:  EdgeInsets.all(Responsive.padding(context, 3)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    (status??"").isNotEmpty? Container(
                                      height: Responsive.boxH(context, 4),
                                      width: Responsive.boxW(context, 35),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(Responsive.padding(context, 1.5)),
                                        color: getSurveyStatusColor(getSurveyStatus(status??"")),
                                        border:Border.all(
                                          color:getSurveyStatusColor(getSurveyStatus(status??""))==ColorHelper.rejectedStatus?Color(0xffBA1A1A):Colors.transparent, // 🔹 Set your desired border color here
                                          width: 1.0,         // Optional: border width
                                        ),
                                      ),
                                      child: Center(
                                          child: Text(
                                              status??"",
                                              style: FontHelper.smallStyle(
                                                  color: getStatusTextColor(getSurveyStatus(status??"")),
                                                  fontWeight: FontWeight.bold),
                                              textAlign: TextAlign.center)
                                      ),
                                    ):SizedBox.shrink(),
                                  ],
                                ),
                              )
                            ],
                          ),
                          _buildKeyValueRow("owner", enterPrise.owner),
                          _buildKeyValueRow(
                              'modifiedBy', enterPrise.modifiedBy),
                          _buildKeyValueRow("Nom ou raison sociale",
                              enterPrise.nameOrBusinessName),

                          _buildKeyValueRow(
                              "Acronyme", enterPrise.acronym),

                          _buildKeyValueRow('enterprise_creation_time',
                              enterPrise.enterpriseCreationTime ?? ""),

                          _buildKeyValueRow(
                              'legalPerson', enterPrise.legalPerson),

                          _buildKeyValueRow(
                              'legalEntity', enterPrise.legalEntity),
                          _buildKeyValueRow(
                              'Forme juridique', enterPrise.legalForm),

                          _buildKeyValueRow(
                              'RCCM (Registre du Commerce et du Crédit Mobilier)',
                              enterPrise
                                  .rccmTradeAndPersonalPropertyCreditRegister),
                          _buildKeyValueRow(
                              'Téléphone', enterPrise.telephone),

                          _buildKeyValueRow('E-mail', enterPrise.email),

                          _buildKeyValueRow('Adresse postale',
                              enterPrise.postalAddress),
                          _buildKeyValueRow('NCC (numéro de compte du contribuable)',
                              enterPrise.nccTaxpayerAccountNumber),
                          _buildKeyValueRow("Téléphone du dirigeant",
                              enterPrise.managerTelephone),
                          _buildKeyValueRow(
                              'NCC', enterPrise.nccTan),
                          _buildKeyValueRow(
                              "Identification Unique du Foncier de Côte d'Ivoire (IDUFCI)",
                              enterPrise
                                  .uniqueLandIdentifierOfIvoryCoast),
                          _buildKeyValueRow("PADA (Projet d'Adressage des Voiries et des Espaces Publics du District d'Abidjan)", enterPrise.pada),
                          _buildKeyValueRow('Nature du local',
                              enterPrise.natureOfPremises),
                          _buildKeyValueRow("Valeur locative annuelle",
                              enterPrise.annualRentalValue),
                          _buildKeyValueRow('Type occupation',
                              enterPrise.occupationType),
                          _buildKeyValueRow('Actionnaire ou associé',
                              enterPrise.shareholderOrPartner),
                          _buildKeyValueRow('ownerNameAndSurname',
                              enterPrise.ownerNameAndSurname),
                          _buildKeyValueRow('ncc', enterPrise.ncc),
                          _buildKeyValueRow('shareholderOwner',
                              enterPrise.shareholderOwner),
                          _buildKeyValueRow("Téléphone",
                              enterPrise.telephoneOfTheOwner),
                          _buildKeyValueRow(
                              'E-mail du propriétaire', enterPrise.ownerEmail),
                          _buildKeyValueRow(
                              'Capital social', enterPrise.shareCapital),
                          _buildKeyValueRow("Début de l'activité",
                              enterPrise.startOfActivity),
                          _buildKeyValueRow(
                              "Secteur d'activité", enterPrise.activityType),
                          _buildKeyValueRow(
                              'Activité principale', enterPrise.mainActivity),
                          _buildKeyValueRow("Détails de l'activité principale",
                              enterPrise.detailsOfTheMainActivity),
                          _buildKeyValueRow('Activités secondaires',
                              enterPrise.secondaryActivities),
                          _buildKeyValueRow(
                              'detailsOfSecondaryActivities',
                              enterPrise.detailsOfSecondaryActivities),
                          _buildKeyValueRow(
                              "Nombre d'activités secondaires",
                              enterPrise.noOfSecondaryActivities),
                          // _buildTable("secondaryActivities", enterPrise.secondaryActivities,enterPrise.detailsOfSecondaryActivities),
                          _buildKeyValueRow("Nombre d'établissements",
                              enterPrise.numberOfEstablishments),
                          _buildKeyValueRow("Nombre d'employés",
                              enterPrise.numberOfEmployees),
                          _buildKeyValueRow(
                              "Chiffre d'affaires", enterPrise.turnover),
                          _buildKeyValueRow(
                              "Régime d'imposition", enterPrise.taxRegime),
                          _buildKeyValueRow(
                              'Informations complémentaires', enterPrise.observations),
                          _buildKeyValueRow('Photos et documents',
                              enterPrise.photosAndDocuments),
                          _buildKeyValueRow('secondaryEstablishments',
                              enterPrise.secondaryEstablishments),
                          _buildKeyValueRow("Numéro de l'enquête associée",
                              enterPrise.cadastralParent),
                        ]
                    )


                  ):
                     SizedBox(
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
                                tr('noEnterpriseData'),
                                textAlign: TextAlign
                                    .center, // Align text in the center
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                        fontSize: Responsive.fontSize(context,
                                            3)), // Customize font size if needed
                              ),
                            ],
                          ),
                        ),
                      ),
      ),
    );
  }
}
Widget _buildTable(String title,String?value1,String?value2){
  if(value1==null && value2==null) return const SizedBox.shrink();
  return SizedBox(
    width: double.infinity,

    child: Card(
      elevation: 2,
        color: Colors.white70,
        margin: EdgeInsets.symmetric(vertical: Responsive.boxH(getCtx()!, 1)),

        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,

          child: FittedBox(
              fit: BoxFit.fitWidth,

              child: DataTable(
                // border: TableBorder(verticalInside: BorderSide(color:Colors.grey,width: 1),top: BorderSide(color:Colors.grey,width: 1),bottom: BorderSide(color:Colors.grey,width: 1),left: BorderSide(color:Colors.grey,width: 1),right: BorderSide(color:Colors.grey,width: 1)),
                columnSpacing: Responsive.boxW(getCtx()!, 7),
                columns:_createColumns() ,rows:_createRows(value1,value2),)),
        )),
  );
}

// Function to create DataColumn dynamically based on the keys of the first row
List<DataColumn> _createColumns() {
  return  [

     const DataColumn(label: Text("secondaryActivities")),
     const DataColumn(label: Text("detailsofsecondaryactivities"))
  ];
}

List<DataRow> _createRows(value1,value2) {
    return [DataRow(
      cells: 
         [DataCell(Text(value1??"")),DataCell(Text(value2??""))]
      
    )];
}

Widget _buildKeyValueRow(String title, String? value) {
  if (value == null || value.isEmpty) return const SizedBox.shrink();

  return Container(
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(getCtx()!, 5),
          vertical: Responsive.padding(getCtx()!, 3.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(title),
            style: FontHelper.captionStyle(color: ColorHelper.editIcon,fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: FontHelper.smallStyle(color: ColorHelper.editIcon,fontWeight: FontWeight.w400,letterSpacing: 0.4)
          ),
        ],
      ),
    ),
  );
}
