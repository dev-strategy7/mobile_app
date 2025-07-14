import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/absent_of_activity_model.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/bottom_sheet_action_widget.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:REPAE/widgets/textfield_widget.dart';
import 'package:REPAE/widgets/video_player.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../helper/font_helper.dart';

class AbsentOfParcelScreen extends StatelessWidget {
   AbsentOfParcelScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}){
     if (args != null) {

       if (args.containsKey("data")) {
         parcelCadastral = args["data"];
       }
       if (args.containsKey("polygons")) {
         polygons = args["polygons"];
       }
       if (args.containsKey("selectedPolygon")) {
         selectedPolygon = args["selectedPolygon"];
       }
     }
   }
   String? cacheDirectory;
   List<Polygon<Object>> polygons = [];
   Polygon? selectedPolygon;

   CadastralData parcelCadastral = CadastralData();
   TextEditingController commentController=TextEditingController();

   Future<void> processFilesCommon({
     required List<PlatformFile> platformFiles,
     required void Function( FileAttachment file) updateFileFn,
     existingFiles
   }) async {
     bool isNew = true;

     for (var platformFile in platformFiles) {
       if (platformFile.path == null) continue;

       final fileName = getCtx()!.read<SurveyCubit>().getFileName(platformFile.path!);

       // Check for duplicates
       isNew = !(existingFiles??[]).any((e) => e.fileName == fileName);


       if (isNew) {
         final fileTo64 = File(platformFile.path!);
         final base64FileData = base64Encode(fileTo64.readAsBytesSync());
         final file = FileAttachment(fileName: fileName, fileData: base64FileData);
         updateFileFn(file);
       }
     }
   }
   void showFilePickerModal({
     required BuildContext context,
     required List<PlatformFile> Function() getPlatformFiles,
     required List<FileAttachment>? Function() getExistingFiles,
     required void Function(FileAttachment file) updateFileFn,
     required Future<void> Function()? openCamera,
   }) {
     showModalBottomSheet(
       useSafeArea: true,
       isScrollControlled: true,
       context: context,
       backgroundColor: ColorHelper.biege,
       shape: RoundedRectangleBorder(
         side: BorderSide(color: ColorHelper.biege),
         borderRadius: BorderRadius.vertical(
           top: Radius.circular(Responsive.boxW(context, 5)),
         ),
       ),
       builder: (BuildContext context) {
         return SafeArea(
           bottom: true,
           top: false,
           minimum: EdgeInsets.only(bottom: Responsive.padding(context, 8)),
           child: Wrap(
             children: [
               ListTile(
                 leading: Icon(Icons.camera),
                 title: Text(
                   tr("captureMedia"),
                   style: FontHelper.captionStyle(
                     color: ColorHelper.textTitle,
                     fontWeight: FontWeight.bold,
                   ),
                 ),
                 onTap: () async {
                   Navigator.pop(context);
                   if (openCamera != null) {
                     await openCamera();
                   }

                   final files =getCtx()!.read<SurveyCubit>().state.userCameraData; // Get files after openCamera
                   if ((files??[]).isEmpty) {
                     debugPrint("No files selected. Skipping processing.");
                     return;
                   }

                   await processFilesCommon(
                     platformFiles: getPlatformFiles(),
                     updateFileFn: updateFileFn,
                     existingFiles: getExistingFiles(),
                   );
                 },
               ),
               ListTile(
                 leading: Icon(Icons.attach_file),
                 title: Text(
                   tr("isValidSize"),
                   style: FontHelper.captionStyle(
                     color: ColorHelper.textTitle,
                     fontWeight: FontWeight.bold,
                   ),
                 ),
                 onTap: () async {
                   Navigator.pop(context);
                   FilePickerResult? result = await FilePicker.platform.pickFiles(
                     allowMultiple: true,
                     compressionQuality: 20,
                     type: FileType.custom,
                     allowedExtensions: ['jpg', 'png', 'jpeg', 'mp4', 'pdf', 'doc', 'docx'],
                   );
                   await processFilesCommon(
                     platformFiles: result?.files ?? [],
                     updateFileFn: updateFileFn,
                   );
                 },
               ),
             ],
           ),
         );
       },
     );
   }

   void _useCamera() {
     showFilePickerModal(
       context: getCtx()!,
       getPlatformFiles: () => [...?getCtx()!.read<SurveyCubit>().state.userCameraData],
         getExistingFiles: () => getCtx()!.read<SurveyCubit>().state.absentOfActivity?.files,
       openCamera: () async => await openScreen(camera),
       updateFileFn: (FileAttachment file) {
         getCtx()!.read<SurveyCubit>().addFileToAbsentOfActivity(file);
       },
     );
   }



   Widget buildAttachmentSection({
     required  Function(int? index) onRemove, List<FileAttachment>? files,
   }) {
     int photoCount = files?.where((f) =>
     f.fileName.toLowerCase().endsWith('.jpg') ||
         f.fileName.toLowerCase().endsWith('.jpeg') ||
         f.fileName.toLowerCase().endsWith('.png') ||
         f.fileName.toLowerCase().endsWith('.gif')
     ).length ?? 0;

     int videoCount = files?.where((f) =>
     f.fileName.toLowerCase().endsWith('.mp4') ||
         f.fileName.toLowerCase().endsWith('.mov') ||
         f.fileName.toLowerCase().endsWith('.avi') ||
         f.fileName.toLowerCase().endsWith('.mkv')
     ).length ?? 0;

     final ctx = getCtx()!;
     return Padding(
       padding: EdgeInsets.symmetric(vertical: Responsive.padding(ctx, 4)),
       child: Column(
         children: [
           ListTile(
             selected: true,
             selectedTileColor: ColorHelper.white,
             contentPadding: EdgeInsets.symmetric(
               horizontal: Responsive.padding(ctx, 7),
               vertical: Responsive.padding(ctx, DeviceType.isMobile(ctx) ? 0 : 2),
             ),
             shape: RoundedRectangleBorder(
               side: BorderSide(color: ColorHelper.buttonBrown),
               borderRadius: BorderRadius.circular(Responsive.padding(ctx, 10)),
             ),
             title: Text(tr("addPhotos"), style: FontHelper.captionStyle(color: ColorHelper.buttonBrown, fontWeight: FontWeight.w400)),
             leading: const Icon(Icons.attach_file, color: ColorHelper.buttonBrown),
             onTap: () =>  _useCamera(),
           ),

           if ((files??[]).isNotEmpty)

             Padding(
               padding: EdgeInsets.symmetric(vertical: Responsive.padding(ctx, 5)),
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 crossAxisAlignment: CrossAxisAlignment.center,
                 children: [
                   Padding(
                     padding: EdgeInsets.all(Responsive.padding(ctx, 5)),
                     child:  Text(
                       "$photoCount photo(s) et $videoCount vidéo(s)",
                       style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                     ),
                   ),
                   Wrap(
                     spacing: Responsive.padding(ctx, 3),
                     runSpacing: Responsive.padding(ctx, 3),
                     children: List.generate((files ?? []).length, (index) {
                       final file = files![index];
                       final base64 = file.fileData;
                       final bytes = base64 != null ? base64Decode(base64) : null;

                       if (bytes == null) {
                         return const Icon(Icons.file_present_sharp, size: 50);
                       }

                       return AttachmentPreview(
                         bytes: bytes,
                         fileName: file.fileName,
                         index: index,
                         ctx: ctx,
                         onRemove: (i) => onRemove(i),
                       );
                     }),
                   ),
                 ],
               ),
             ),

         ],
       ),
     );
   }


   @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr("absentOfActivity"),
            style: getTextTheme(context).bodyLarge?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 4), color: ColorHelper.textTitle),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<SurveyCubit,SurveyState>(
          builder: (context,state) {
            LatLng userLocation = (state.currentLocation) ?? const LatLng(0, 0);
            return SingleChildScrollView(
              child: Stack(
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
                                    stream: state.currentPosition,
                                    builder: (context, snapshot) {
                                      final Position? position = snapshot.hasData ? snapshot.data : null;
                                      if (!snapshot.hasData) {
                                        // toast(context, 'Location not available');
                                      } else {}
                                      return FlutterMap(
                                        options: MapOptions(
                                          initialCenter: LatLng(
                                            double.parse((parcelCadastral.latitude ?? '0').toString()),
                                            double.parse((parcelCadastral.longitude ?? '0').toString()),
                                          ),
                                          interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                                          initialZoom: 18,
                                          keepAlive: true,
                                          minZoom: 2,
                                        ),
                                        children: [
                                          TileLayer(
                                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                            userAgentPackageName: "com.example.REPAE",
                                            additionalOptions: {
                                              'User-Agent': 'com.example.REPAE/1.0 (phanindra.softsuave@gmail.com)',
                                            },
                                            tileProvider: CachedTileProvider(
                                              store: HiveCacheStore(
                                                cacheDirectory,
                                              ), // Cache duration (optional)
                                            ),
                                          ),
                                          Stack(
                                            children: [
                                              PolygonLayer(
                                                polygons: polygons,
                                              ),
                                              if (selectedPolygon != null)
                                                PolygonLayer(
                                                  polygons: [
                                                    Polygon(
                                                      points: selectedPolygon?.points ?? [],
                                                      color: ColorHelper.biege.withValues(alpha: 0.8),
                                                      label: selectedPolygon?.label,
                                                      labelStyle: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w800),
                                                      borderColor: Colors.deepPurple,
                                                      borderStrokeWidth: 2.0,
                                                    )
                                                  ],
                                                ),
                                            ],
                                          ),
                                          MarkerLayer(
                                            markers: [
                                              ...(state.cadastralMapEnterpriseData?.message ?? []).map((element) {
                                                var status = getSurveyStatus(element.status ?? "");
                                                Random random = Random();

                                                double baseLat = double.tryParse(element.cadastralParentDetails?[0].latitude ?? '0') ?? 0.0;
                                                double baseLon = double.tryParse(element.cadastralParentDetails?[0].longitude ?? '0') ?? 0.0;

                                                double latOffset = (random.nextDouble() - 0.5) * 0.000180; // ±5 meters
                                                double lonOffset = (random.nextDouble() - 0.5) * 0.000180; // ±5 meters

                                                return Marker(
                                                  point: LatLng(baseLat + latOffset, baseLon + lonOffset),
                                                  child: CircleAvatar(
                                                    backgroundColor: Colors.transparent,
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: getSurveyStatusColor(status),
                                                        borderRadius: BorderRadius.circular(Responsive.boxH(context, 2)),
                                                        border: Border.all(color: (status == SurveyStatus.supervisorRejected || status == SurveyStatus.saidCheifRejected) ? Colors.red : Colors.white, width: 3), // Thin white border
                                                      ),
                                                      height: Responsive.padding(context, 4),
                                                      width: Responsive.padding(context, 4),
                                                    ),
                                                  ),
                                                );
                                              }),
                                              Marker(
                                                point: LatLng(
                                                  double.parse((position?.latitude ?? userLocation.latitude).toString()),
                                                  double.parse((position?.longitude ?? userLocation.longitude).toString()),
                                                ),
                                                child: const Icon(Icons.location_pin, color: Colors.red),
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
                                          text: parcelCadastral.cadastralParcel ?? "",
                                          style: FontHelper.smallStyle(
                                            fontWeight: FontWeight.w400,
                                            color: ColorHelper.editIcon,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: Responsive.boxH(context, 1)), // optional spacing
                                  Text(
                                    parcelCadastral.name ?? "",
                                    style: FontHelper.smallStyle(
                                      fontWeight: FontWeight.bold,
                                      color: ColorHelper.textTitle,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.boxH(context, 1)), // opti onal spacing
                                  Row(
                                    children: [
                                      Text(
                                        'Section: ${ parcelCadastral.section ?? ""}',
                                        style: FontHelper.smallStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(width: Responsive.boxW(context, 1)),
                                      Text(
                                        'LOTS: ${ parcelCadastral.lots ?? ""}',
                                        style: FontHelper.smallStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      SizedBox(width: Responsive.boxW(context, 1)),
                                      Text(
                                        'ILOTS: ${parcelCadastral.ilots ?? ":-"}',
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
                     Padding(
                       padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4),vertical: Responsive.padding(context, 5)),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           SizedBox(height: Responsive.boxH(context, 1),),
                           TextFieldBox(
                             isRequired:true,
                             labelText: "Ajouter un commentaire",maxLines: 6,
                             controller: commentController,
                             onChange: (value){
                                commentController.text=value;
                                 getCtx()!.read<SurveyCubit>().addAbsentOfActivity(name: parcelCadastral.name??"",text:value ,isAbsentOfEconomicActivity: "Yes");

                             }),

                           Row(
                             crossAxisAlignment: CrossAxisAlignment.start, // Optional: align top
                             children: [
                               Expanded( // Let the attachment section take remaining space
                                 child: buildAttachmentSection(
                                   files: context.read<SurveyCubit>().state.absentOfActivity?.files,
                                   onRemove: (index) {
                                     getCtx()!.read<SurveyCubit>().removeAbsentOfActivityFiles(index);
                                   },
                                 ),
                               ),
                               Padding(
                                 padding: EdgeInsets.only(
                                   left: Responsive.padding(context, 1),
                                   top: 8.0, // Optional: adjust vertical alignment
                                 ),
                                 child: Text(
                                   '*',
                                   style: TextStyle(
                                     color: Colors.red,
                                     fontSize: Responsive.fontSize(context, 5),
                                   ),
                                 ),
                               ),
                             ],
                           ),


                           BottomSheetActionWidget(
                             onCancel: () {
                               showDialog(
                                 context: context,
                                 builder: (BuildContext dialogContext) {
                                   return AlertDialog(
                                     contentPadding: EdgeInsets.all(Responsive.fontSize(context, 8)),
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
                                                   style: getTextTheme(context).bodyLarge?.copyWith(color: ColorHelper.text, fontSize: Responsive.fontSize(context, 3)),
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
                                                   style: getTextTheme(context).bodyLarge?.copyWith(color: ColorHelper.white, fontSize: Responsive.fontSize(context, 3)),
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
                             },
                             onSave: () async {
                               bool isValid = true;
                               String errorMessage = "";

                               await getCtx()!.read<SurveyCubit>().addAbsentOfActivity();

                               if((state.absentOfActivity?.files??[]).isEmpty || (state.absentOfActivity?.detail?.details ??"").isEmpty){
                               errorMessage="${tr("pleaseAddAllRequiredField")}/${tr("files")}";
                               isValid=false;
                             }

                             if(!isValid){
                               toast(context, errorMessage,isError: true);
                               return;
                             }


                               var res=await getCtx()!.read<SurveyCubit>().createAbsentOfActivityDetails(parcelCadastral);
                               if(res!=null){
                                 back();
                               }
                             },
                               areAllFieldsFilled:true  )
                         ],
                       ),
                     )

                    ],
                  ),
                  Visibility(visible: state.getTemplateProcessState == ProcessState.loading, child: buildLoader(context))

                ],
              ),
            );
          }
        ),
      ),
    );
  }
}
