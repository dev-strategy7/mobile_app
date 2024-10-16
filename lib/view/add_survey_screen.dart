import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/bottom_sheet_action_widget.dart';
import 'package:survey_app/widgets/custom_container_widget.dart';
import 'package:survey_app/widgets/custom_tab_bar.dart';
import 'package:survey_app/widgets/textfield_widget.dart';

import 'add_files.dart';

class AddSurveyScreen extends StatelessWidget {
  AddSurveyScreen({super.key});

  final _currentScreenNotifier = ValueNotifier(0);
  final _currentLocation = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: ValueListenableBuilder(
          valueListenable: _currentScreenNotifier,
          builder: (context, int value, _) {
            return Scaffold(
              appBar: AppBar(
                title: Text(tr("addSurvey"),style: getTextTheme(context).bodyLarge?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 4),),),
                centerTitle: true,
              ),
              body: Column(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        CustomTabWidget(
                          onChange: (value) {
                            _currentScreenNotifier.value = value;
                          },
                        ),
                        value == 1
                            ? const Flexible(child: FilePickerWidget())
                            : Flexible(child: detailsWidget(context))
                      ],
                    ),
                  ),
                  BottomSheetActionWidget(onCancel: () {
                    back();
                  }, onSave: () async {
                    var vm = context.read<SurveyViewModel>();
                    if ((vm.list ?? []).isNotEmpty) {
                      if((vm.list.firstOrNull?.formPostData??{}).isNotEmpty) {

                        await vm.createSurvey();
                        back();
                      }else{
                        toast(context, "Please add all required field",isError: true);

                      }
                    }else{
                      toast(context, "Please add atleast 1 enterprise",isError: true);
                    }
                  })
                ],
              ),
            );
          }),
    );
  }

  Consumer<SurveyViewModel> detailsWidget(BuildContext context) {
    return Consumer<SurveyViewModel>(
      builder: (context, data, _) {
        Placemark place = (data.getCurrentAddress);
        _currentLocation.text =
            "${place.name},${place.street},${place.country},${place.postalCode}";
        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
          child: SingleChildScrollView(
            child: Column(
              children: [
                /// Building Name
                 TextFieldWidget(
                  labelText: tr("enter_build_name"),
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                TextFieldWidget(
                  labelText: tr("addressCadastral"),
                  textFontSize: Responsive.fontSize(context, 4),
                  controller: _currentLocation,
                  suffix: IconButton(
                    onPressed: () {
                      context.read<SurveyViewModel>().getCurrentLocation();
                    },
                    icon: const Icon(Icons.location_searching,
                        color: Colors.black),
                  ),
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                TextButton(
                  onPressed: () {
                    context.read<SurveyViewModel>().addEnterPrise();
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: Colors.green),
                      SizedBox(width: Responsive.boxW(context, 1.5)),
                      Text(
                        tr("addCompany"),
                        style: getTextTheme(context).bodyLarge?.copyWith(fontSize: Responsive.fontSize(context, 3)),

                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.list.length,
                  shrinkWrap: true,
                  // Ensure ListView adapts to its content size
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, 2),
                      ),
                      child: InkWell(
                          onTap: () {
                            openScreen(enterpriseDetails,
                                args: LinkedHashMap.from({
                                  "enterPriseData": data.list[index],
                                  "index": index
                                }));
                          },
                          child: CustomContainerWidget(
                              text: data.list[index].companyName ?? "")),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
