import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/db_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/enterprise_data_model.dart';
import 'package:survey_app/model/template_model.dart';
import 'package:survey_app/widgets/shimmer.dart';

import '../model/cadestral_survey_model.dart';

class CadastralPage extends StatelessWidget {
  // CadastralData data = CadastralData();

  CadastralPage(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: ColorHelper.limeGreen,
      body: Padding(
        padding: EdgeInsets.all(Responsive.padding(context, 7)),
        child: BlocBuilder<SurveyCubit, SurveyState>(

          builder: (context, data) {
            return data.enterPriseLoadingState == ProcessState.loading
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
                : (data.enterPriseData?.data??[]).isNotEmpty
                    ? ListView.builder(
                        itemCount: data.enterPriseData!.data?.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          EnterPrise enterPrise =
                              data.enterPriseData?.data?[index] ?? EnterPrise();
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: Responsive.padding(context, 2)),
                            child: ExpansionTile(
                                collapsedShape: RoundedRectangleBorder(
                                    side: const BorderSide(color: Colors.black),
                                    borderRadius: BorderRadius.circular(
                                      Responsive.boxH(context, 2),
                                    )),
                                shape: const RoundedRectangleBorder(
                                  side: BorderSide(color: Colors.transparent),
                                ),
                                title: Text(enterPrise.name ?? ""),
                                children: [
                                  // _buildKeyValueRow("Numéro de l'enquête associée", enterPrise.name),
                                  _buildKeyValueRow("owner", enterPrise.owner),
                                  _buildKeyValueRow(
                                      'modifiedBy', enterPrise.modifiedBy),
                                  _buildKeyValueRow("Nom ou raison sociale",
                                      enterPrise.nameOrBusinessName),
                                  //
                                  _buildKeyValueRow(
                                      "Acronyme", enterPrise.acronym),
                                  //
                                  _buildKeyValueRow('enterprise_creation_time',
                                      enterPrise.enterpriseCreationTime ?? ""),
                                  //
                                  _buildKeyValueRow(
                                      'legalPerson', enterPrise.legalPerson),
                                  //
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
                                ]),
                          );
                        })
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
                      );
          },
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

  return SizedBox(
    width: double.infinity,
    child: Card(
      elevation: 2,
      // color:  Theme.of(getCtx()!).cardTheme.color,
      color: Colors.white70,
      margin: EdgeInsets.symmetric(vertical: Responsive.boxH(getCtx()!, 1)),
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
                    color: Colors.blueGrey[800],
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
