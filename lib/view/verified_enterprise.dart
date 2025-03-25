import 'dart:collection';

import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/widgets/shimmer.dart';

import '../model/cadestral_survey_model.dart';

class VerifiedEnterprise extends StatelessWidget {

  VerifiedEnterprise(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if(args.containsKey('data')){
        enterPrise=args['data'];

      }
    }
  }
  IdentificationEnterPrise enterPrise = IdentificationEnterPrise();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: ColorHelper.limeGreen,
      body:
         (enterPrise.toJson().isNotEmpty)? SingleChildScrollView(
           child: Column(
                    // IdentificationEnterPrise enterPrise =
                    //     data.identificationEnterPriseData?.data?[index] ?? IdentificationEnterPrise();
                   children:[
                            _buildKeyValueRow("Company address", enterPrise.companyAddress),
                            _buildKeyValueRow("Latitude", enterPrise.latitude),
                            _buildKeyValueRow("Longitude", enterPrise.longitude),
                            _buildKeyValueRow("Region", enterPrise.region),
                            _buildKeyValueRow("Municipality", enterPrise.municipality),
                            _buildKeyValueRow("Section", enterPrise.section),
                            _buildKeyValueRow("Ilot", enterPrise.ilot),
                            _buildKeyValueRow("Lot", enterPrise.lot),
                            _buildKeyValueRow("Cadastral Parcel Number", enterPrise.cadastralParcelNumber),
                            _buildKeyValueRow("Name or trade name", enterPrise.nameOrTradeName),
                            _buildKeyValueRow("Photos and Images", enterPrise.photosAndImages),
                            _buildKeyValueRow("Geographical location", enterPrise.geographicalLocation),
                            _buildKeyValueRow("Other information", enterPrise.otherInformation),
                            _buildKeyValueRow("Type of land", enterPrise.typeOfLand),
                            _buildKeyValueRow("PADA Number", enterPrise.padaNumber),
                            _buildKeyValueRow("Door number", enterPrise.doorNumber),
                            _buildKeyValueRow("Type of occupied premises", enterPrise.typeOfOccupiedPremises),
                            _buildKeyValueRow("Building number", enterPrise.buildingNumber?.toString()),
                            _buildKeyValueRow("Level (Ground Floor, 1st Floor, ..., 10th Floor, etc.)", enterPrise.levelGroundFloor1stFloor10thFloorEtc?.toString()),
                            _buildKeyValueRow("Name or trade name", enterPrise.nameOrTradeName1),
                            _buildKeyValueRow("Email address", enterPrise.emailAddress),
                            _buildKeyValueRow("Date and time of the appointment", enterPrise.dateAndTimeOfTheAppointment),
                            _buildKeyValueRow("Respondents phone number", enterPrise.respondentsPhoneNumber),
                            _buildKeyValueRow("Managers phone number", enterPrise.managersPhoneNumber),
           
                          ]),
         )

                : SizedBox(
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
            )

    );
  }
}


Widget _buildKeyValueRow(String title, String? value) {
  if (value == null || value.isEmpty) return const SizedBox.shrink();

  return Container(
    padding: EdgeInsets.symmetric(),

    width: double.infinity,
    child: Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10)),side: BorderSide(color: ColorHelper.cyan, )),
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: Responsive.boxH(getCtx()!, 1),horizontal: Responsive.boxW(getCtx()!, 3)),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(getCtx()!, 5),
            vertical: Responsive.padding(getCtx()!, 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(title),
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
