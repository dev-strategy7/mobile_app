import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/enterprise_data_model.dart';
import 'package:survey_app/widgets/shimmer.dart';

class CadastralPage extends StatelessWidget {
  CadastralData data = CadastralData();

  CadastralPage(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        data = args["data"];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
                : data.enterPriseData!.data!.isNotEmpty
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
                                    side: BorderSide(color: Colors.black),
                                    borderRadius: BorderRadius.circular(
                                      Responsive.boxH(context, 2),
                                    )),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Colors.transparent),
                                ),
                                title: Text(enterPrise.name ?? ""),
                                children: [
                                  _buildKeyValueRow('name', enterPrise.name),
                                  _buildKeyValueRow('owner', enterPrise.owner),
                                  _buildKeyValueRow(
                                      'modifiedBy', enterPrise.modifiedBy),
                                  _buildKeyValueRow('nameOrBusinessName',
                                      enterPrise.nameOrBusinessName),
                                  //
                                  _buildKeyValueRow(
                                      'acronym', enterPrise.acronym),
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
                                      'legalForm', enterPrise.legalForm),
                                  //
                                  _buildKeyValueRow(
                                      'rccmTradeAndPersonalPropertyCreditRegister',
                                      enterPrise
                                          .rccmTradeAndPersonalPropertyCreditRegister),
                                  _buildKeyValueRow(
                                      'telephone', enterPrise.telephone),
                                  //
                                  _buildKeyValueRow('email', enterPrise.email),
                                  //
                                  _buildKeyValueRow('postalAddress',
                                      enterPrise.postalAddress),
                                  _buildKeyValueRow('nccTaxpayerAccountNumber',
                                      enterPrise.nccTaxpayerAccountNumber),
                                  _buildKeyValueRow('managerTelephone',
                                      enterPrise.managerTelephone),
                                  _buildKeyValueRow(
                                      'nccTan', enterPrise.nccTan),
                                  _buildKeyValueRow(
                                      'uniqueLandIdentifierOfIvoryCoast',
                                      enterPrise
                                          .uniqueLandIdentifierOfIvoryCoast),
                                  _buildKeyValueRow('pada', enterPrise.pada),
                                  _buildKeyValueRow('naturePremises',
                                      enterPrise.natureOfPremises),
                                  _buildKeyValueRow('annualRentalValue',
                                      enterPrise.annualRentalValue),
                                  _buildKeyValueRow('occupationType',
                                      enterPrise.occupationType),
                                  _buildKeyValueRow('shareholderOrPartner',
                                      enterPrise.shareholderOrPartner),
                                  _buildKeyValueRow('ownerNameAndSurname',
                                      enterPrise.ownerNameAndSurname),
                                  _buildKeyValueRow('ncc', enterPrise.ncc),
                                  _buildKeyValueRow('shareholderOwner',
                                      enterPrise.shareholderOwner),
                                  _buildKeyValueRow('telephoneOfTheOwner',
                                      enterPrise.telephoneOfTheOwner),
                                  _buildKeyValueRow(
                                      'ownerEmail', enterPrise.ownerEmail),
                                  _buildKeyValueRow(
                                      'shareCapital', enterPrise.shareCapital),
                                  _buildKeyValueRow('startOfActivity',
                                      enterPrise.startOfActivity),
                                  _buildKeyValueRow(
                                      'activityType', enterPrise.activityType),
                                  _buildKeyValueRow(
                                      'mainActivity', enterPrise.mainActivity),
                                  _buildKeyValueRow('detailsOfTheMainActivity',
                                      enterPrise.detailsOfTheMainActivity),
                                  _buildKeyValueRow('secondaryActivities',
                                      enterPrise.secondaryActivities),
                                  _buildKeyValueRow(
                                      'detailsOfSecondaryActivities',
                                      enterPrise.detailsOfSecondaryActivities),
                                  _buildKeyValueRow('numberOfEstablishments',
                                      enterPrise.numberOfEstablishments),
                                  _buildKeyValueRow('numberOfEmployees',
                                      enterPrise.numberOfEmployees),
                                  _buildKeyValueRow(
                                      'turnover', enterPrise.turnover),
                                  _buildKeyValueRow(
                                      'taxRegime', enterPrise.taxRegime),
                                  _buildKeyValueRow(
                                      'form4', enterPrise.observations),
                                  _buildKeyValueRow('photosAndDocuments',
                                      enterPrise.photosAndDocuments),
                                  _buildKeyValueRow('secondaryEstablishments',
                                      enterPrise.secondaryEstablishments),
                                  _buildKeyValueRow('cadastralParcel',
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

Widget _buildKeyValueRow(String title, String? value) {
  if (value == null || value.isEmpty) return SizedBox.shrink();

  return Container(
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
