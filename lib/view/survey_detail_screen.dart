import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/get_all_form_data.dart';

class SurveyDetailScreen extends StatelessWidget {
  GetAllSurveyData data = GetAllSurveyData();

  SurveyDetailScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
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
      body: SingleChildScrollView(
        child: Padding(
          padding:  EdgeInsets.all(Responsive.padding(context, 4)),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              buildDetailItem("name", data.name),
              buildDetailItem("owner", data.owner),
              // buildDetailItem("Document Status", data.docstatus),
              // buildDetailItem("Index", idx?.toString()),
              buildDetailItem("nameOrBusinessName", data.nameOrBusinessName),
              buildDetailItem("acronym", data.acronym),
              buildDetailItem("status", data.status),
              buildDetailItem("naturalPerson", data.naturalPerson),
              buildDetailItem("legalEntity", data.legalEntity),
              buildDetailItem("legalForm", data.legalForm),
              buildDetailItem("rccm",
                  data.rccmTradeAndPersonalPropertyCreditRegister),
              buildDetailItem("telephone", data.telephone),
              buildDetailItem("email", data.email),
              buildDetailItem("postalAddress", data.postalAddress),
              // buildDetailItem("NCC Taxpayer Account Number", nccTaxpayerAccountNumber?.toString()),
              // buildDetailItem("Non-Existent NCC", nonExistentNcc),
              buildDetailItem("managerTelephone", data.managerTelephone),
              // buildDetailItem("Existing NCC", existingNcc),
              // buildDetailItem("NCC Forgotten", nccForgotten),
              buildDetailItem("uli",
                  data.uniqueLandIdentifierOfIvoryCoast),
              buildDetailItem("PADA", data.pada),
              buildDetailItem("naturePremises", data.natureOfPremises),
              buildDetailItem(
                  "annualRentalValue", data.annualRentalValue?.toString()),
              buildDetailItem("occupationType", data.occupationType),
              buildDetailItem(
                  "lastNameAndFirstName", data.lastNameAndFirstName),
              buildDetailItem("NCC", data.ncc),
              buildDetailItem("shareholderTelephone", data.shareholderTelephone),
              buildDetailItem("shareholderEmail", data.shareholderEmail),
              buildDetailItem("shareCapital", data.shareCapital?.toString()),
              buildDetailItem("startOfActivity", data.startOfActivity),
              buildDetailItem("mainActivity", data.mainActivity),
              buildDetailItem(
                  "detailsOfTheMainActivity", data.detailsOfSecondaryActivities),
              buildDetailItem(
                  "secondaryActivities", data.secondaryActivities?.toString()),
              buildDetailItem("detailsSecondaryActivities",
                  data.detailsOfSecondaryActivities),
              buildDetailItem("numberEstablishments",
                  data.numberOfEstablishments?.toString()),
              buildDetailItem(
                  "numberOfEmployees", data.numberOfEmployees?.toString()),
              buildDetailItem("turnover", data.turnover?.toString()),
              buildDetailItem("taxRegime", data.taxRegime),
              buildDetailItem("photosDocuments", data.photosAndDocuments),
              buildDetailItem(
                  "secondaryEstablishments", data.secondaryEstablishments),
              buildDetailItem("serviceMap", data.serviceMap),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build each detail item, shown only if the value is non-null
  Widget buildDetailItem(String title, String? value) {
    if (value == null || value.isEmpty)
      return const SizedBox.shrink(); // Return empty space if no value
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(tr(title),
                style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                    fontSize: Responsive.fontSize(getCtx()!, 4),
                    fontWeight: FontWeight.bold)),
          ),
          Text(": ",
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                  fontSize: Responsive.fontSize(getCtx()!, 4),
                  fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(value,
                style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                      fontSize: Responsive.fontSize(getCtx()!, 4),
                    )),
          ),
        ],
      ),
    );
  }
}
