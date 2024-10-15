import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/model/get_all_form_data.dart';
import 'package:survey_app/view_model/map_view_model.dart';

class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<SurveyViewModel>().getSurveyData(context);
    return Scaffold(
      body: Selector<SurveyViewModel, GetAllSurveyModel?>(
          selector: (context, data) => data.getAllSurveyModel,
          builder: (context, data, _) {
            return (data?.data ?? []).isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true,
                    itemCount: data?.data?.length,
                    itemBuilder: (context, index) {
                      var surveyData = data?.data![index];
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Colors.black26)),
                          title: Text(surveyData?.nameOrBusinessName ?? ""),
                        ),
                      );
                    })
                : const Text("No Survey Available");
          }),
    );
  }
}
