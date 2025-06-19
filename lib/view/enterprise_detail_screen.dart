import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/identification_template_model.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/widgets/bottom_sheet_action_widget.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../bloc/auth_cubit.dart';
import '../widgets/elevated_button.dart';
import '../widgets/new_card_widget.dart';


class EnterpriseDetailScreen extends StatefulWidget {
  EnterPriseData enterPriseData = EnterPriseData();
  int index = 0;
  CadastralData parcelCadastral = CadastralData();
  SurveyStatus status=SurveyStatus.pendingVerification;
  Polygon? selectedPolygon;
  List<Polygon<Object>> polygons=[];
  EnterpriseDetailScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {

    if (args != null) {
      if (args.containsKey("index")) {
        index = args["index"];
      }
      if (args.containsKey("enterPriseData")) {
        enterPriseData = args["enterPriseData"];
      }
      if (args.containsKey("data")) {
        parcelCadastral = args["data"];
      }
      if (args.containsKey("status")) {
        status = args["status"];
      }
      if (args.containsKey("selectedPolygon")) {
        selectedPolygon = args["selectedPolygon"];
      }
      if (args.containsKey("polygons")) {
        polygons = args["polygons"];
      }

    }
  }

  @override
  State<EnterpriseDetailScreen> createState() => _EnterpriseDetailScreenState();
}

class _EnterpriseDetailScreenState extends State<EnterpriseDetailScreen>  with WidgetsBindingObserver{
  bool areAllFieldsFilled = true;
  int fileCount = 0;
  String? cacheDirectory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);


  }


  getFileSizeInMb(String filePath) async {
    try {
      final file = File(filePath);
      final fileSizeInBytes = await file.length();
      final fileSizeInMb = fileSizeInBytes / (1024 * 1024);
      debugPrint("File size: ${fileSizeInMb.toStringAsFixed(2)} MB");
      if (fileSizeInMb <= 20) {
        return true;
      } else {
        toast(getCtx()!, tr("isValidSize"));

        return false;
      }
    } catch (e) {
      debugPrint("Error: $e");
      return false;
    }
  }
  processFiles(result,isCam,enterPriseIndex)async {
    if (result != null) {
      List<PlatformFile>?platformFiles = result;

      bool isNew = true;

      // Retrieve existing files from the provider
      List existingFiles = getCtx()!.read<SurveyCubit>().state.list![enterPriseIndex].identifyFormPostData?['files'] ?? [];

      for (var platformFile in platformFiles??[]) {
        // Check if the file already exists in the list
        isNew = !existingFiles.any((e) =>
        e['file_name'] ==
            getCtx()!
                .read<SurveyCubit>()
                .getFileName(platformFile.path!));
        var isValid=await getFileSizeInMb(platformFile.path!);

        // Validate conditions for new files
        if (fileCount >= 5) {
          toast(getCtx()!, tr("max5"), isError: true);
          break; // Stop adding files once the limit is reached
        }

        if (platformFile.path != null && isNew && isValid) {
          // Increment file count
          fileCount++;

          // Convert the file to Base64
          File fileTo64 = File(platformFile.path!);
          String base64FileData = base64Encode(fileTo64.readAsBytesSync());
          var fileName = getCtx()!
              .read<SurveyCubit>()
              .getFileName(platformFile.path ?? "");

          // Create a file entry
          var file = {
            "file_name": fileName,
            "file_data": base64FileData,
          };

          // Update the file list
          getCtx()!.read<SurveyCubit>().updateFiles(
              enterPriseIndex, file,
              isUpdateUI: true, isFileModified: true, isFile: true,isIdFormFile:true);
        }
      }
    }
  }
  void _useCamera() {
    showModalBottomSheet(
      useSafeArea: true,
      isScrollControlled: true,
      context: getCtx()!,
      backgroundColor: ColorHelper.biege,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: ColorHelper.biege2),
        borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.boxW(getCtx()!, 5))),
      ),
      builder: (BuildContext context) {

        return SafeArea(
          bottom: true,
          top:false,
          minimum: EdgeInsets.only(bottom: Responsive.padding(context, 8)),
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera),
                title: Text(tr("captureMedia"),
                    style: FontHelper.captionStyle(color: ColorHelper.textTitle,fontWeight: FontWeight.bold)
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await openScreen(camera,args:LinkedHashMap.from({
                    "appointmentForm":true
                  }));
                  await processFiles([...?getCtx()!.read<SurveyCubit>().state.identityUserCameraData],true,widget.index);
                },

              ),
              ListTile(
                leading: Icon(Icons.attach_file),

                onTap: () async {
                  Navigator.pop(context);
                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    allowMultiple: true,
                    compressionQuality: 20,
                    type: FileType.custom,
                    allowedExtensions: [
                      'jpg',
                      'png',
                      'jpeg',
                      'mp4',
                      'pdf',
                      'doc',
                      'docx'
                    ],
                  );
                  await processFiles(result?.files, false,widget.index);

                },
                title: Text(
                  tr("isValidSize"),
                  style: FontHelper.captionStyle(color: ColorHelper.textTitle,fontWeight: FontWeight.bold)
                ),
              ),


            ],
          ),
        );
      },
    );
  }

   Widget buildAttachField(enterPriseIndex) {
    // Logic for attachment
    return Padding(
        padding:
        EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 4)),
        child: Column(
          children: [

            ListTile(
              selected: true,
              selectedTileColor: ColorHelper.white,
              contentPadding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(getCtx()!, 7),
                  vertical: Responsive.padding(
                      getCtx()!, DeviceType.isMobile(getCtx()!) ? 0 : 2)),
              shape: RoundedRectangleBorder(
                side:  BorderSide(color: ColorHelper.buttonBrown),
                borderRadius:
                BorderRadius.circular(Responsive.padding(getCtx()!, 10)),
              ),
              title: Text(
                tr("addPhotos"),
                style: FontHelper.captionStyle(color: ColorHelper.buttonBrown,fontWeight: FontWeight.w400)),
              leading: GestureDetector(
                  child:
                  const Icon(Icons.attach_file,color: ColorHelper.buttonBrown)
              ),
              onTap: (){
                _useCamera();
              },
            ),



            if (getCtx()!.read<SurveyCubit>().state.list![enterPriseIndex].identifyFormPostData?['files'] != null &&
                getCtx()!.read<SurveyCubit>().state.list![enterPriseIndex].identifyFormPostData?['files'].isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: Responsive.padding(getCtx()!, 5),
                ), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center, // Align content to the start of the column
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        tr("unsaved"),
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: ColorHelper.orangeButton,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: Responsive.padding(getCtx()!, 3), // Horizontal spacing between items
                      runSpacing: Responsive.padding(getCtx()!, 3), // Vertical spacing between rows
                      children: getCtx()!
                          .read<SurveyCubit>()
                          .state
                          .list![enterPriseIndex]
                          .identifyFormPostData?['files']
                          ?.map<Widget>((file) {
                        String? base64String = file['file_data'];
                        Uint8List? bytes = base64String != null ? base64Decode(base64String) : null;

                        return Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                bytes != null
                                    ? Card(
                                  elevation: 5.0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                    child: Image.memory(
                                      bytes,
                                      width: Responsive.screenW(getCtx()!, 20),
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.file_present_sharp, size: 50),
                                    ),
                                  ),
                                )
                                    : const Icon(Icons.file_present_sharp, size: 50),
                                const SizedBox(height: 5),
                                SizedBox(
                                  width: Responsive.screenW(getCtx()!, 20),
                                  child: Text(
                                    file['file_name'] ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: Responsive.fontSize(getCtx()!, 4)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  getCtx()!.read<SurveyCubit>().removeIdFiles(enterPriseIndex, file);
                                  fileCount > 0 ? fileCount-- : fileCount;
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4), // Optional: control icon padding inside the circle
                                  decoration: const BoxDecoration(
                                    color: Colors.black, // Background color of the circle
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.clear,
                                    size: 24,
                                    color: Colors.white, // Icon color for better contrast
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList() ??
                          [],
                    )

                  ],
                ),
              ),
            const SizedBox.shrink(),


            // Wrap for network images (second section)
            if (getCtx()!.read<SurveyCubit>().state.list![enterPriseIndex].identifyFormPostData?['detail']['files'] != null)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 5)), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        "Your Files",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: Colors.green,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: Responsive.padding(getCtx()!, 3), // horizontal spacing
                      runSpacing: Responsive.padding(getCtx()!, 3), // vertical spacing
                      children: getCtx()!
                          .read<SurveyCubit>()
                          .state
                          .list![enterPriseIndex]
                          .identifyFormPostData?['detail']['files']
                          ?.map<Widget>((file) {
                        final imageWidget = file['netImg'] != null
                            ? Image.memory(
                          file['netImg'],
                          width: Responsive.screenW(getCtx()!, 20),
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.file_present_sharp, size: 50),
                        )
                            : Image.network(
                          'https://portail.groupstrategy7.com${file['file_url']}',
                          width: Responsive.screenW(getCtx()!, 20),
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.file_present_sharp, size: 50),
                        );

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Card(
                              elevation: 5.0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                child: imageWidget,
                              ),
                            ),
                            const SizedBox(height: 5),
                            SizedBox(
                              width: Responsive.screenW(getCtx()!, 20),
                              child: Text(
                                file['file_name'] ?? 'Unnamed File',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        );
                      }).toList() ??
                          [],
                    )

                  ],
                ),
              ),
            const SizedBox.shrink(),

          ],
        ));
  }

  getFileSizeInMb2(String filePath) async {
    try {
      final file = File(filePath);
      final fileSizeInBytes = await file.length();
      final fileSizeInMb = fileSizeInBytes / (1024 * 1024);
      debugPrint("File size: ${fileSizeInMb.toStringAsFixed(2)} MB");
      if (fileSizeInMb <= 20) {
        return true;
      } else {
        toast(getCtx()!, tr("isValidSize"));

        return false;
      }
    } catch (e) {
      debugPrint("Error: $e");
      return false;
    }
  }
  processFiles2(result,isCam,provider,enterPriseIndex)async {
    if (result != null) {
      List<PlatformFile>?platformFiles = result;

      bool isNew = true;

      // Retrieve existing files from the provider
      List existingFiles = provider.list![enterPriseIndex].formPostData?['files'] ?? [];

      for (var platformFile in platformFiles??[]) {
        // Check if the file already exists in the list
        isNew = !existingFiles.any((e) =>
        e['file_name'] ==
            getCtx()!
                .read<SurveyCubit>()
                .getFileName(platformFile.path!));
        var isValid=await getFileSizeInMb2(platformFile.path!);

        // Validate conditions for new files
        if (fileCount >= 5) {
          toast(getCtx()!, tr("max5"), isError: true);
          break; // Stop adding files once the limit is reached
        }

        if (platformFile.path != null && isNew && isValid) {
          // Increment file count
          fileCount++;

          // Convert the file to Base64
          File fileTo64 = File(platformFile.path!);
          String base64FileData = base64Encode(fileTo64.readAsBytesSync());
          var fileName = getCtx()!
              .read<SurveyCubit>()
              .getFileName(platformFile.path ?? "");

          // Create a file entry
          var file = {
            "file_name": fileName,
            "file_data": base64FileData,
          };

          // Update the file list
          getCtx()!.read<SurveyCubit>().updateFiles(
              enterPriseIndex, file,
              isUpdateUI: true, isFileModified: true, isFile: true);
        }
      }
    }
  }
  void _useCamera2(provider,enterPriseIndex) {
    showModalBottomSheet(
      useSafeArea: true,
      isScrollControlled: true,
      context: getCtx()!,
      backgroundColor: ColorHelper.biege,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: ColorHelper.biege),
        borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.boxW(getCtx()!, 5))),
      ),
      builder: (BuildContext context) {

        return SafeArea(
          bottom: true,
          top:false,
          minimum: EdgeInsets.only(bottom: Responsive.padding(context, 8)),
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera),
                title: Text(tr("captureMedia"),
                    style: FontHelper.captionStyle(color: ColorHelper.textTitle,fontWeight: FontWeight.bold)
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await openScreen(camera);
                  await processFiles2([...?getCtx()!.read<SurveyCubit>().state.userCameraData], true,provider,enterPriseIndex);
                },

              ),
              ListTile(
                leading: Icon(Icons.attach_file),

                onTap: () async {
                  Navigator.pop(context);
                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    allowMultiple: true,
                    compressionQuality: 20,
                    type: FileType.custom,
                    allowedExtensions: [
                      'jpg',
                      'png',
                      'jpeg',
                      'mp4',
                      'pdf',
                      'doc',
                      'docx'
                    ],
                  );
                  await processFiles2(result?.files, false,provider,enterPriseIndex);

                },
                title: Text(
                  tr("isValidSize"),
                  style: FontHelper.captionStyle(color: ColorHelper.textTitle,fontWeight: FontWeight.bold),

        ),
              ),


            ],
          ),
        );
      },
    );
  }

  Widget buildAttachField2(enterPriseIndex, SurveyState provider) {
    // Logic for attachment
    return Padding(
        padding:
        EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 1)),
        child: Column(
          children: [

            ListTile(
              selected: true,
              selectedTileColor: ColorHelper.white,
              contentPadding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(getCtx()!, 6),
                  vertical: Responsive.padding(
                      getCtx()!, DeviceType.isMobile(getCtx()!) ? 0 : 2)),
              shape: RoundedRectangleBorder(
                side:  BorderSide(color: ColorHelper.buttonBrown),
                borderRadius:
                BorderRadius.circular(Responsive.padding(getCtx()!, 10)),
              ),
              title: Text(
                  tr("addPhotos"),
                  style: FontHelper.captionStyle(color: ColorHelper.buttonBrown,fontWeight: FontWeight.w400),
              ),
              leading: GestureDetector(
                  child:
                  const Icon(Icons.attach_file,color: ColorHelper.buttonBrown,)
              ),
              onTap: (){
                _useCamera2(provider,enterPriseIndex);
              },
            ),



            if (provider.list![enterPriseIndex].formPostData?['files'] != null &&
                provider.list![enterPriseIndex].formPostData?['files'].isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: Responsive.padding(getCtx()!, 5),
                ), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center, // Align content to the start of the column
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        tr("unsaved"),
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: ColorHelper.orangeButton,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: Responsive.padding(getCtx()!, 3), // Horizontal spacing between items
                      runSpacing: Responsive.padding(getCtx()!, 3), // Vertical spacing between rows
                      children: provider.list![enterPriseIndex].formPostData?['files']?.map<Widget>((file) {
                        String? base64String = file['file_data'];
                        Uint8List? bytes = base64String != null ? base64Decode(base64String) : null;

                        return Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                bytes != null
                                    ? Card(
                                  elevation: 5.0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                    child: Image.memory(
                                      bytes,
                                      width: Responsive.screenW(getCtx()!, 20),
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.file_present_sharp, size: 50),
                                    ),
                                  ),
                                )
                                    : const Icon(Icons.file_present_sharp, size: 50),
                                const SizedBox(height: 5),
                                SizedBox(
                                  width: Responsive.screenW(getCtx()!, 20),
                                  child: Text(
                                    file['file_name'] ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: Responsive.fontSize(getCtx()!, 4)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  getCtx()!.read<SurveyCubit>().removeFiles(enterPriseIndex, file);
                                  fileCount > 0 ? fileCount-- : fileCount;
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.clear,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList() ?? [],
                    )

                  ],
                ),
              ),
            const SizedBox.shrink(),


            // Wrap for network images (second section)
            if (provider.list![enterPriseIndex].formPostData?['detail']['files'] != null)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 5)), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        "Your Files",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: Colors.green,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: Responsive.padding(getCtx()!, 3), // Horizontal spacing
                      runSpacing: Responsive.padding(getCtx()!, 3), // Vertical spacing
                      children: provider.list![enterPriseIndex].formPostData?['detail']['files']
                          ?.map<Widget>((file) {
                        final Uint8List? netImgBytes = file['netImg'];
                        final String? fileUrl = file['file_url'];
                        final String fileName = file['file_name'] ?? 'Unnamed File';

                        return Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Card(
                                  elevation: 5.0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                    child: netImgBytes != null
                                        ? Image.memory(
                                      netImgBytes,
                                      width: Responsive.screenW(getCtx()!, 20),
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.file_present_sharp, size: 50),
                                    )
                                        : Image.network(
                                      'https://portail.groupstrategy7.com$fileUrl',
                                      width: Responsive.screenW(getCtx()!, 20),
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.file_present_sharp, size: 50),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                SizedBox(
                                  width: Responsive.screenW(getCtx()!, 20),
                                  child: Text(
                                    fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: Responsive.fontSize(getCtx()!, 4)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.clear,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList() ?? [],
                    )

                  ],
                ),
              ),
            const SizedBox.shrink(),

          ],
        ));
  }



  @override
  Widget build(BuildContext context) {


    return SafeArea(
      bottom: true,
      top:false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.enterPriseData.companyName ?? "",
            style: getTextTheme(context).bodyLarge?.copyWith(
                  fontSize: Responsive.fontSize(getCtx()!, 4),
              color: ColorHelper.textTitle
                ),
          ),
          centerTitle: true,
        ),
        backgroundColor: ColorHelper.white,
        body: BlocBuilder<SurveyCubit, SurveyState>(
            builder: (context, data) {
              LatLng userLocation =
                  (data.currentLocation) ?? const LatLng(0, 0);
              bool isDisabled =
                  data.list?[widget.index]?.formPostData?['detail']?['name'] != null &&
                      context.read<AuthCubit>().state.userData?.data?.name != "Administrator" &&
                      context.read<AuthCubit>().state.userData?.data?.roles?.any(
                              (r) => r.role == "Investigator" || r.role == "Investigator Assessment Agent"
                      ) == true &&
                      widget.status == SurveyStatus.pendingVerification;
              // for (CustomIdentityTemplateData formData in data.identificationTemplateData?.customIdentityTemplateData ?? []) {
              //   for (IdentityFields field in formData.fields ?? []) {
              //
              //     if (field.required == 1 &&
              //         (data.list![widget.index]
              //             .identifyFormPostData?['detail'][field.fieldName ?? ""] ==
              //             null ||
              //             data
              //                 .list![widget.index].identifyFormPostData?['detail'][field.fieldName ?? ""]
              //                 .toString()
              //                 .isEmpty==true)) {
              //
              //       if(formData.fieldName!.contains("general_information")) {
              //         context.read<SurveyCubit>().updateFormStatus("À compléter"," Informations générales");
              //       }
              //       if(formData.fieldName!.contains("activity_identification")){
              //         context.read<SurveyCubit>().updateFormStatus("À compléter", "Identification de l’activité");
              //
              //       }
              //       if(formData.fieldName!.contains("schedule_an_appointment")){
              //         context.read<SurveyCubit>().updateFormStatus("À compléter", 'Fixer un rendez-vous');
              //       }
              //
              //     }
              //   }
              //   // if (!isValid) {
              //   //   break; // Exit the outer loop if any validation fails
              //   // }
              // }
              // for (CustomTemplateData formData
              // in data.templateData?.customTemplateData ?? []) {
              //   for (Fields field in formData.fields ?? []) {
              //     if (field.required == 1 &&
              //         (data.list![widget.index]
              //             .formPostData?['detail'][field.fieldName ?? ""] ==
              //             null ||
              //             data
              //                 .list![widget.index].formPostData?['detail'][field.fieldName ?? ""]
              //                 .toString()
              //                 .isEmpty==true)) {
              //       if(formData.fieldName!.contains("tax")) {
              //         context.read<SurveyCubit>().updateFormStatus("À compléter","form1");
              //       }
              //       if(formData.fieldName!.contains("head")){
              //         context.read<SurveyCubit>().updateFormStatus("À compléter", "form2");
              //
              //       }
              //       if(formData.fieldName!.contains("activity")){
              //         context.read<SurveyCubit>().updateFormStatus("À compléter", 'form3');
              //       }
              //       if(formData.fieldName!.contains("details")){
              //         context.read<SurveyCubit>().updateFormStatus("À compléter", 'form4');
              //       }
              //
              //     }
              //   }
              //
              // }
            return Stack(
                  alignment: Alignment.center,
                  children: [

                    Column(
                      children: [
                        Container(
                          color: ColorHelper.biege,
                          padding: EdgeInsets.all(Responsive.padding(context, 3)),
                          
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(Responsive.boxW(context, 1.5)),
                                child: SizedBox(
                                  height: MediaQuery.of(context).size.height * 0.1,
                                  width: MediaQuery.of(context).size.height * 0.1,
                                  child: StreamBuilder<Position>(
                                      stream: data.currentPosition,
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
                                              double.parse((widget.parcelCadastral
                                                  .latitude ??
                                                  '0')
                                                  .toString()),
                                              double.parse((widget.parcelCadastral
                                                  .longitude ??
                                                  '0')
                                                  .toString()),
                                            ),
                                            interactionOptions:
                                            const InteractionOptions(
                                                flags: InteractiveFlag.none),
                                            initialZoom: 18,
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
                                            Stack(
                                              children: [
                                                PolygonLayer(
                                                  polygons: widget.polygons,
                                                ),
                                                if (widget.selectedPolygon != null)
                                                  PolygonLayer(
                                                    polygons: [
                                                      Polygon(
                                                        points: widget.selectedPolygon?.points??[],
                                                        color: ColorHelper.biege.withValues(alpha: 0.8),
                                                        label: widget.selectedPolygon?.label,
                                                        labelStyle: TextStyle(color: Colors.deepPurple,fontWeight: FontWeight.w800),
                                                        borderColor: Colors.deepPurple,
                                                        borderStrokeWidth: 2.0,
                                                      )
                                                    ],
                                                  ),
                                              ],
                                            ),
                                            MarkerLayer(
                                              markers: [
                                                ...(data.cadastralMapEnterpriseData?.message ?? []).map((element) {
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
                                                              .circular(Responsive.boxH(context, 2)),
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
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 5)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Parcelle cadastrale:\n',
                                            style: FontHelper.smallStyle(
                                              color: ColorHelper.textTitle,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: widget.parcelCadastral.cadastralParcel ?? "",
                                            style: FontHelper.smallStyle(
                                              fontWeight: FontWeight.w400,
                                              color: ColorHelper.editIcon,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: Responsive.boxH(context, 1)),// optional spacing
                                    Text(
                                      widget.parcelCadastral.name ?? "",
                                      style: FontHelper.smallStyle(
                                        fontWeight: FontWeight.bold,
                                        color: ColorHelper.textTitle,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.boxH(context, 1)), // opti onal spacing
                                    Row(
                                      children: [
                                        Text(
                                          'Section: ${widget.parcelCadastral.section ?? ""}',
                                          style: FontHelper.smallStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        SizedBox(width: Responsive.boxW(context, 1)),
                                        Text(
                                          'LOTS: ${widget.parcelCadastral.lots ?? ""}',
                                          style: FontHelper.smallStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        SizedBox(width: Responsive.boxW(context, 1)),
                                        Text(
                                          'ILOTS: ${widget.parcelCadastral.ilots ?? ":-"}',
                                          style: FontHelper.smallStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )

                            ],
                          ),
                        ),
                        // Use DefaultTabController for tabs
                        Expanded(
                          child: DefaultTabController(
                            length: 2,
                            initialIndex: (data.selectedForm??0 - 1).clamp(0, 1),
                            child: Column(
                              children: [
                                Container(
                                  color: Colors.white,
                                  child: TabBar(
                                    labelColor: ColorHelper.buttonBrown,
                                    unselectedLabelColor: Colors.grey,
                                    indicatorColor: ColorHelper.buttonBrown,
                                    indicatorWeight: 3,
                                    labelStyle: FontHelper.smallStyle(color: ColorHelper.buttonBrown,fontWeight: FontWeight.w400),
                                    onTap: (index) {
                                      setState(() {
                                        data.selectedForm = index;
                                      });
                                    },
                                    tabs: [
                                      Tab(text: tr("identityForm")),
                                      Tab(text: tr("enterpriseForm")),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: TabBarView(

                                    physics: const NeverScrollableScrollPhysics(),
                                    children: [
                                      // Tab 1: Identifier et géolocaliser
                                      SingleChildScrollView(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4), vertical: Responsive.padding(context, 4)),
                                          child: !isDisabled?Column(
                                            children: [
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                     tr("companyName"),
                                                      style: FontHelper.captionStyle(color: ColorHelper.editIcon,fontWeight: FontWeight.w400)
                                                    ),
                                                  ),
                                                  Visibility(
                                                    visible: true,
                                                    child: Padding(
                                                      padding: EdgeInsets.only(
                                                          left: Responsive.padding(context, 1)),
                                                      child: Text(
                                                        '*',
                                                        style: TextStyle(
                                                          color: Colors.brown,
                                                          fontSize: Responsive.fontSize(context, 4),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                          TextField(
                                            style: FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.w400),
                                            controller: TextEditingController(text:data.list![widget.index].identifyFormPostData?['detail']["name_or_trade_name"]?? ""),
                                            decoration: InputDecoration(
                                              hintText: 'Nom ou raison sociale',
                                              hintStyle:  FontHelper.smallStyle(color: Colors.black38,fontWeight: FontWeight.w400),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                            onChanged: (value){
                                                getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(widget.index,'name_or_trade_name' , value.trim());
                                            },
                                          ),

                                              buildAttachField(widget.index),
                                              SizedBox(height: Responsive.boxH(context, 2)),

                                              NewCardWidget(
                                                title: "Informations générales",
                                                subtitle: data.subtitle?["Informations générales"] ,
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(identificationDataFormScreen,
                                                      args: LinkedHashMap.from({
                                                        "index": 0,
                                                        "enterPriseIndex": widget.index,
                                                        "parcelCadastral": widget.parcelCadastral,
                                                      }));

                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']?? "À compléter", "Informations générales");
                                                },
                                              ),
                                              NewCardWidget(
                                                title: 'Identification de l’activité',
                                                subtitle:  data.subtitle?["Identification de l’activité"],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(identificationDataFormScreen,
                                                      args: LinkedHashMap.from({
                                                        "index": 1,
                                                        "enterPriseIndex": widget.index,
                                                        "parcelCadastral": widget.parcelCadastral,
                                                      }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter", "Identification de l’activité");


                                                },
                                              ),
                                              NewCardWidget(
                                                title: 'Fixer un rendez-vous',
                                                subtitle: data.subtitle?["Fixer un rendez-vous"],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(identificationDataFormScreen,
                                                      args: LinkedHashMap.from({
                                                        "index": 2,
                                                        "enterPriseIndex": widget.index,
                                                        "parcelCadastral": widget.parcelCadastral,
                                                      }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter",'Fixer un rendez-vous');

                                                },
                                              ),
                                            ],
                                          ):Container(),
                                        ),
                                      ),
                                      // Tab 2: Contrôler l'activité
                                      SingleChildScrollView(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.padding(context, 4),
                                            vertical: Responsive.padding(context, 4),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                        tr("companyName"),
                                                        style: FontHelper.captionStyle(color: ColorHelper.editIcon,fontWeight: FontWeight.w400)
                                                    ),
                                                  ),
                                                  Visibility(
                                                    visible: true,
                                                    child: Padding(
                                                      padding: EdgeInsets.only(
                                                          left: Responsive.padding(context, 1)),
                                                      child: Text(
                                                        '*',
                                                        style: TextStyle(
                                                          color: Colors.brown,
                                                          fontSize: Responsive.fontSize(context, 4),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              TextField(
                                                style: FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.w400),
                                                controller: TextEditingController(text:data.list![widget.index].formPostData?['detail']["name_or_business_name"]?? ""),
                                                autofocus: false,
                                                decoration: InputDecoration(
                                                  hintText: 'Nom ou raison sociale',
                                                  hintStyle:  FontHelper.smallStyle(color: Colors.black38,fontWeight: FontWeight.w400),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 2),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  border: OutlineInputBorder(
                                                    borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                ),
                                                onChanged: (value){
                                                  getCtx()!.read<SurveyCubit>().updateSurveyData(widget.index,'name_or_business_name' , value.trim());
                                                },
                                              ),


                                              SizedBox(height: Responsive.boxH(context, 2)),
                                              buildAttachField2(widget.index,getCtx()!.read<SurveyCubit>().state),

                                              SizedBox(height: Responsive.boxH(context, 2)),
                                              NewCardWidget(
                                                title: tr('form1'),
                                                subtitle: data.subtitle?['form1'],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                    "index": 0,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter",'form1');
                                                },
                                              ),
                                              NewCardWidget(
                                                title: tr('form2'),
                                                subtitle: data.subtitle?['form2'],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                 final subtitle=await  openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                    "index": 1,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter",'form2');

                                                },
                                              ),
                                              NewCardWidget(
                                                title: tr('form3'),
                                                subtitle: data.subtitle?['form3'],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                    "index": 2,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter",'form3');

                                                },
                                              ),
                                              NewCardWidget(
                                                title: tr('form4'),
                                                subtitle: data.subtitle?['form4'],
                                                onTap: () async {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  context.read<SurveyCubit>().initFields(widget.index);
                                                  final subtitle=await openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                    "index": 3,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                                  context.read<SurveyCubit>().updateFormStatus(subtitle?['subtext']??"À compléter",'form4');

                                                },
                                              ),
                                              SizedBox(height: 80), // Add bottom space for padding above BottomSheetActionWidget
                                            ],
                                          ),
                                        ),
                                      ),

                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        (data.getTemplateProcessState != ProcessState.loading )

                        ?   (data.list?[widget.index]?.formPostData?['detail']['name']!=null &&
                            context.read<AuthCubit>().state.userData?.data?.name !="Administrator" &&
              context.read<AuthCubit>().state.userData?.data?.roles?.any((r)=>r.role=="Investigator" || r.role == "Investigator Assessment Agent")==true &&
                            widget.status==SurveyStatus.pendingVerification )? Container():
                            BottomSheetActionWidget(
                            onCancel: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return  AlertDialog(
                                    contentPadding:EdgeInsets.all(Responsive.fontSize(context, 8)) ,
                                    backgroundColor: ColorHelper.white,
                                    content: Text(tr("cancelWarningMessage")),
                                    actions: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Ensures buttons are on opposite sides
                                        children: [
                                          Expanded(
                                            child: MyButton(
                                              borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                              gradient: const LinearGradient(colors: [ColorHelper.white, ColorHelper.white]),
                                              borderColor: ColorHelper.borderButton,
                                              onPressed: () {
                                                Navigator.pop(dialogContext);
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.all(Responsive.fontSize(context, 1)),
                                                child: Text(
                                                  tr("stayOnPage"),
                                                  style: getTextTheme(context).bodyLarge?.copyWith(
                                                      color: ColorHelper.text,
                                                      fontSize: Responsive.fontSize(context, 3)),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10), // Add spacing between buttons
                                          Expanded(
                                            child: MyButton(
                                              borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                              gradient: const LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                                              borderColor: ColorHelper.buttonBrown,
                                              onPressed: () {
                                                Navigator.pop(dialogContext); // Close the dialog
                                                back(); // Navigate back
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.all(Responsive.fontSize(context, 1)),
                                                child: Text(
                                                  tr("discardChanges"),
                                                  style: getTextTheme(context).bodyLarge?.copyWith(
                                                      color: ColorHelper.white,
                                                      fontSize: Responsive.fontSize(context, 3)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );

                                },
                              );
                        }, onSave: () async{
                          bool isValid = true;
                          String errorMessage = "";
                          if(data.selectedForm==0){
                            // Iterate over all custom template data
                            for (CustomIdentityTemplateData formData
                            in data.identificationTemplateData?.customIdentityTemplateData ?? []) {
                              for (IdentityFields field in formData.fields ?? []) {
                                if(data.list![widget.index]
                                    .identifyFormPostData?['detail']["name_or_trade_name"] ==
                                    null ||
                                    data
                                        .list![widget.index].identifyFormPostData?['detail']["name_or_trade_name"]
                                        .toString()
                                        .isEmpty==true){
                                  isValid=false;
                                  errorMessage="Enterprise name is required";
                                  break;
                                }
                                if (field.required == 1 &&
                                    (data.list![widget.index]
                                        .identifyFormPostData?['detail'][field.fieldName ?? ""] ==
                                        null ||
                                        data
                                            .list![widget.index].identifyFormPostData?['detail'][field.fieldName ?? ""]
                                            .toString()
                                            .isEmpty==true)) {
                                  isValid = false;
                                  errorMessage =
                                  "${tr("someFieldsMissing")} ${formData.fieldName!.contains("general_information") ? tr('idForm1') : formData.fieldName!.contains("activity_identification") ? tr('idForm2') : formData.fieldName!.contains("schedule_an_appointment") ? tr('idForm3'): ""} Tab";
                                  break;
                                }
                              }
                              if (!isValid) {
                                break; // Exit the outer loop if any validation fails
                              }
                            }

                            if (!isValid) {
                              // Show error message using a SnackBar or any other way
                              toast(context, errorMessage, isError: true);
                            } else {
                              if (data.list![widget.index].identifyFormPostData?['detail']["name_or_trade_name"] != null) {
                                context.read<SurveyCubit>().addInIdentityEnterpriseName(
                                    widget.index);
                                }
                              if ((data.list ?? []).isNotEmpty) {
                                if ((data.list?[widget.index]
                                    ?.identifyFormPostData?[
                                'detail'] ??
                                    {})
                                    .isNotEmpty) {

                                  var saveRes = await context
                                      .read<SurveyCubit>()
                                      .saveIdentitySurvey(
                                      widget.parcelCadastral,data.list?[widget.index]);

                                  if (saveRes != null && saveRes!=false) {

                                    back();
                                    toast(getCtx()!,
                                        tr("surveyIdentificationSavedSuccessfully"),
                                        isError: false);
                                  }
                                }else {
                                  toast(context, tr("pleaseAddAllRequiredField"),
                                      isError: true);
                                }
                              }
                              }
                              // If form is valid, proceed with saving


                          }
                          else{
                            // Iterate over all custom template data
                            for (CustomTemplateData formData
                            in data.templateData?.customTemplateData ?? []) {
                              for (Fields field in formData.fields ?? []) {
                                if(data.list![widget.index]
                                    .formPostData?['detail']["name_or_business_name"] ==
                                    null ||
                                    data
                                        .list![widget.index].formPostData?['detail']["name_or_business_name"]
                                        .toString()
                                        .isEmpty==true){
                                  isValid=false;
                                  errorMessage="Enterprise name is required";
                                  break;
                                }
                                if (field.required == 1 &&
                                    (data.list![widget.index]
                                        .formPostData?['detail'][field.fieldName ?? ""] ==
                                        null ||
                                        data
                                            .list![widget.index].formPostData?['detail'][field.fieldName ?? ""]
                                            .toString()
                                            .isEmpty==true)) {
                                  isValid = false;
                                  errorMessage =
                                  "${tr("someFieldsMissing")} ${formData.fieldName!.contains("tax") ? tr('form1') : formData.fieldName!.contains("head") ? tr('form2') : formData.fieldName!.contains("activity") ? tr('form3'): tr('form4')} Tab";
                                  break;
                                }
                              }
                              if (!isValid) {
                                break; // Exit the outer loop if any validation fails
                              }
                            }

                            if (!isValid) {
                              // Show error message using a SnackBar or any other way
                              toast(context, errorMessage, isError: true);
                            }
                            else {
                              // if (data.list![widget.index].formPostData?['detail']["name"] != null) {
                              //   context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
                              // }
                              // else {
                              //   context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
                              // }
                              if ((data.list ?? []).isNotEmpty) {
                                try {
                                    if ( (data
                                        .selectedForm !=null)  && (data.list?[widget.index]
                                        ?.formPostData?[
                                    'detail'] ??
                                        {}).isNotEmpty) {
                                      var saveRes = await context
                                          .read<SurveyCubit>()
                                          .saveSurvey(widget.parcelCadastral,data.list?[widget.index]);

                                      if (saveRes != null) {
                                        back();
                                        toast(getCtx()!,
                                            tr("surveySavedSuccessfully"),
                                            isError: false);
                                      }
                                    }else {
                                      toast(context, tr("pleaseAddAllRequiredField"),
                                          isError: true);
                                    }


                                } catch (e) {
                                  debugPrint(e.toString());
                                }


                              } else {
                                toast(context,
                                    tr("pleaseAddAtleastOneEnterprise"),
                                    isError: true);
                              }
                              // If form is valid, proceed with saving
                              // back();
                            }
                          }

                        }, areAllFieldsFilled: areAllFieldsFilled,
                        ): Text(tr("dataSync")),

                      ],
                    ),
                    Visibility(
                        visible: data.createSurveyProcessState ==
                            ProcessState.loading,
                        child: buildLoader(context))
                  ],
                );
          }
        )


      ),
    );
  }
}
