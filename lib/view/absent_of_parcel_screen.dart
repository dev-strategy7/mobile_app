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
import 'package:REPAE/widgets/attachments_preview.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
// Add these imports for video compression
import 'package:video_compress/video_compress.dart';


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
  TextEditingController commentController = TextEditingController();

  // Constants for file limits
  static const int maxImages = 3;
  static const int maxVideos = 1;
  static const int maxVideoSizeMB = 10; // 5MB limit for videos
  static const int imageCompressionQuality = 20; // Already set in your code

  // Helper method to check if file is image
  bool _isImageFile(String fileName) {
    final ext = fileName.toLowerCase();
    return ext.endsWith('.jpg') || ext.endsWith('.jpeg') ||
        ext.endsWith('.png') || ext.endsWith('.gif');
  }

  // Helper method to check if file is video
  bool _isVideoFile(String fileName) {
    final ext = fileName.toLowerCase();
    return ext.endsWith('.mp4') || ext.endsWith('.mov') ||
        ext.endsWith('.avi') || ext.endsWith('.mkv');
  }

  // Get current file counts
  Map<String, int> _getFileCounts(List<FileAttachment>? files) {
    int imageCount = 0;
    int videoCount = 0;

    for (var file in files ?? []) {
      if (_isImageFile(file.fileName)) {
        imageCount++;
      } else if (_isVideoFile(file.fileName)) {
        videoCount++;
      }
    }

    return {'images': imageCount, 'videos': videoCount};
  }

  // Compress video file
  Future<File?> _compressVideo(String videoPath) async {
    try {
      final info = await VideoCompress.compressVideo(
        videoPath,
        quality: VideoQuality.MediumQuality, // You can adjust this
        deleteOrigin: false,
      );
      return info?.file;
    } catch (e) {
      debugPrint('Video compression failed: $e');
      return null;
    }
  }

  // Check video file size
  Future<bool> _isVideoSizeValid(String videoPath) async {
    try {
      final file = File(videoPath);
      final fileSizeInBytes = await file.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
      print("File size && $fileSizeInMB");
      return fileSizeInMB <= maxVideoSizeMB;
    } catch (e) {
      debugPrint('Error checking video size: $e');
      return false;
    }
  }

  Future<void> processFilesCommon({
    required List<PlatformFile> platformFiles,
    required void Function(FileAttachment file) updateFileFn,
    List<FileAttachment>? existingFiles,
  }) async {
    final ctx = getCtx()!;
    final fileCounts = _getFileCounts(existingFiles);
    int currentImageCount = fileCounts['images']!;
    int currentVideoCount = fileCounts['videos']!;

    for (var platformFile in platformFiles) {
      if (platformFile.path == null) continue;

      final fileName = ctx.read<SurveyCubit>().getFileName(platformFile.path!);
      final isImage = _isImageFile(fileName);
      final isVideo = _isVideoFile(fileName);

      // Check for duplicates
      bool isDuplicate = (existingFiles ?? []).any((e) => e.fileName == fileName);
      if (isDuplicate) {
        continue;
      }

      // Check file type limits
      if (isImage && currentImageCount >= maxImages) {
        toast(ctx, "Maximum de $maxImages images autorisées", isError: true);
        continue;
      }

      if (isVideo && currentVideoCount >= maxVideos) {
        toast(ctx, "Maximum de $maxVideos vidéo autorisée", isError: true);
        continue;
      }


      try {
        String base64FileData='';
        String finalFileName = fileName;

        if (isVideo) {
          // Check video size first
          if (await _isVideoSizeValid(platformFile.path!)) {
            // Show loading dialog for compression
            // showDialog(
            //   context: ctx,
            //   barrierDismissible: false,
            //   builder: (context) => const AlertDialog(
            //     content: Row(
            //       children: [
            //         CircularProgressIndicator(),
            //         SizedBox(width: 16),
            //         Text("Compressing video..."),
            //       ],
            //     ),
            //   ),
            // );

            // Compress video
            // final compressedVideo = await _compressVideo(platformFile.path!);

            // Navigator.of(ctx).pop(); // Close loading dialog

            // if (compressedVideo == null) {
            //   toast(ctx, "Video compression failed", isError: true);
            //   continue;
            // }

            // Use compressed file
            base64FileData = base64Encode(File(platformFile.path!).readAsBytesSync());
            // finalFileName = "$fileName";

          } else {
            // ✅ Already valid, no need to compress
            toast(ctx, "Le fichier vidéo est trop volumineux (max $maxVideoSizeMB Mo)", isError: true);
            continue;
          }

        } else {
          // Handle image files (already compressed by file picker)
          final fileTo64 = File(platformFile.path!);
          base64FileData = base64Encode(fileTo64.readAsBytesSync());
        }

        final file = FileAttachment(fileName: finalFileName, fileData: base64FileData);
        updateFileFn(file);

        // Update counts
        if (isImage) currentImageCount++;
        if (isVideo) currentVideoCount++;

      } catch (e) {
        debugPrint('Error processing file $fileName: $e');
        toast(ctx, "Erreur lors du traitement du fichier : $fileName", isError: true);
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
    final fileCounts = _getFileCounts(getExistingFiles());
    final canAddImages = fileCounts['images']! < maxImages;
    final canAddVideos = fileCounts['videos']! < maxVideos;

    if (!canAddImages && !canAddVideos) {
      toast(context, "Nombre maximum de fichiers atteint ($maxImages images, $maxVideos vidéo)", isError: true);
      return;
    }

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
                    isTab: DeviceType.isTablet(context),
                    color: ColorHelper.textTitle,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Images: ${fileCounts['images']}/$maxImages, Videos: ${fileCounts['videos']}/$maxVideos",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  if (openCamera != null) {
                    await openCamera();
                  }

                  final files = getCtx()!.read<SurveyCubit>().state.userCameraData;
                  if ((files ?? []).isEmpty) {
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
                    isTab: DeviceType.isTablet(context),
                    color: ColorHelper.textTitle,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Images: ${fileCounts['images']}/$maxImages, Videos: ${fileCounts['videos']}/$maxVideos",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  // Determine allowed extensions based on current limits
                  List<String> allowedExtensions = [];
                  if (canAddImages) {
                    allowedExtensions.addAll(['jpg', 'png', 'jpeg']);
                  }
                  if (canAddVideos) {
                    allowedExtensions.addAll(['mp4']);
                  }

                  if (allowedExtensions.isEmpty) {
                    toast(context, "Maximum files reached", isError: true);
                    return;
                  }

                  FilePickerResult? result = await FilePicker.platform.pickFiles(
                    allowMultiple: true,
                    compressionQuality: imageCompressionQuality,
                    type: FileType.custom,
                    allowedExtensions: allowedExtensions,
                  );

                  await processFilesCommon(
                    platformFiles: result?.files ?? [],
                    updateFileFn: updateFileFn,
                    existingFiles: getExistingFiles(),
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
    bool isTab = false,
    required Function(int index) onRemove,
    List<FileAttachment>? files,
  }) {
    final fileCounts = _getFileCounts(files);
    int photoCount = fileCounts['images']!;
    int videoCount = fileCounts['videos']!;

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
              vertical: Responsive.padding(ctx, DeviceType.isMobile(ctx) ? 0 : 1.5),
            ),
            shape: RoundedRectangleBorder(
              side: BorderSide(color: ColorHelper.buttonBrown),
              borderRadius: BorderRadius.circular(Responsive.padding(ctx, 10)),
            ),
            title: Text(
                tr("addPhotos"),
                style: FontHelper.captionStyle(isTab: isTab,color: ColorHelper.buttonBrown, fontWeight: FontWeight.w400)
            ),
            subtitle: Text(
              "Max: $maxImages images, $maxVideos video",
              style: TextStyle(fontSize: isTab ? 16 :12 , color: Colors.grey[600]),
            ),
            leading:  Icon(Icons.attach_file, color: ColorHelper.buttonBrown, size: isTab ? 30 : null,),
            onTap: () => {
              FocusManager.instance.primaryFocus?.unfocus(),
              _useCamera()
            },
          ),

          if ((files ?? []).isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: Responsive.padding(ctx, 5)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.all(Responsive.padding(ctx, 5)),
                    child: Text(
                      "$photoCount/$maxImages photo(s) et $videoCount/$maxVideos vidéo(s)",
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
                      return GestureDetector(
                        onTap: () {
                          openScreen(
                            fullScreenSlider,
                            args: LinkedHashMap.from({
                              "images": files,
                              "index": index,
                            }),
                          );
                        },
                        child: AttachmentPreview(
                          bytes: bytes,
                          fileName: file.fileName,
                          index: index,
                          ctx: ctx,
                          onRemove: (i) => onRemove(i),
                        ),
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
    bool isValid = true;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop,result){
        if (didPop && isValid) {
          getCtx()!.read<SurveyCubit>().clearAbsentOfActivityFiles();
        }
      },
      child: SafeArea(
        bottom: true,
        top: false,
        minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              tr("absentOfActivity"),
              style: getTextTheme(context).bodyLarge?.copyWith(
                  fontSize: Responsive.fontSize(getCtx()!, DeviceType.isTablet(context)? 3.5 : 4),
                  color: ColorHelper.textTitle
              ),
            ),
            centerTitle: true,
          ),
          body: BlocListener<SurveyCubit,SurveyState>(
            listenWhen: (oldState,newState){
              return oldState.createAbsentOfActivityState!=newState.createAbsentOfActivityState;
            },
            listener: (context,state){
              if (state.createAbsentOfActivityState == ProcessState.done) {
                back(); // navigate only when done
              } else if (state.createAbsentOfActivityState == ProcessState.error) {
                toast(context, "Failed to upload", isError: true);
              }
            },
            child: BlocBuilder<SurveyCubit, SurveyState>(
                  builder: (context, state) {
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
                                        height: MediaQuery.of(context).size.height * (DeviceType.isTablet(context) ? 0.12 : 0.1),
                                        width: MediaQuery.of(context).size.height * (DeviceType.isTablet(context) ?0.12 : 0.1),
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
                                                      ),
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
      
                                                        double latOffset = (random.nextDouble() - 0.5) * 0.000180;
                                                        double lonOffset = (random.nextDouble() - 0.5) * 0.000180;
      
                                                        return Marker(
                                                          point: LatLng(baseLat + latOffset, baseLon + lonOffset),
                                                          child: CircleAvatar(
                                                            backgroundColor: Colors.transparent,
                                                            child: Container(
                                                              decoration: BoxDecoration(
                                                                color: getSurveyStatusColor(status),
                                                                borderRadius: BorderRadius.circular(Responsive.boxH(context, 2)),
                                                                border: Border.all(color: (status == SurveyStatus.supervisorRejected || status == SurveyStatus.saidCheifRejected) ? Colors.red : Colors.white, width: 3),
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
                                            }
                                        ),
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
                                                    isTab: DeviceType.isTablet(context),
                                                    color: ColorHelper.textTitle,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: parcelCadastral.cadastralParcel ?? "",
                                                  style: FontHelper.smallStyle(
                                                    isTab: DeviceType.isTablet(context),
                                                    fontWeight: FontWeight.w400,
                                                    color: ColorHelper.editIcon,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: Responsive.boxH(context, 1)),
                                          Text(
                                            parcelCadastral.name ?? "",
                                            style: FontHelper.smallStyle(
                                              isTab: DeviceType.isTablet(context),
                                              fontWeight: FontWeight.bold,
                                              color: ColorHelper.textTitle,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.boxH(context, 1)),
                                          Row(
                                            children: [
                                              Text(
                                                'Section: ${parcelCadastral.section ?? ""}',
                                                style: FontHelper.smallStyle(
                                                  isTab: DeviceType.isTablet(context),
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              SizedBox(width: Responsive.boxW(context, 1)),
                                              Text(
                                                'LOTS: ${parcelCadastral.lots ?? ""}',
                                                style: FontHelper.smallStyle(
                                                  isTab: DeviceType.isTablet(context),
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              SizedBox(width: Responsive.boxW(context, 1)),
                                              Text(
                                                'ILOTS: ${parcelCadastral.ilots ?? ":-"}',
                                                style: FontHelper.smallStyle(
                                                  isTab: DeviceType.isTablet(context),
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
                                padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.padding(context, 4),
                                    vertical: Responsive.padding(context, DeviceType.isTablet(context) ?3 : 5)
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: Responsive.boxH(context, 1)),
                                    TextFieldBox(
                                        isRequired: true,
                                        isTab: DeviceType.isTablet(context),
                                        labelText: "Ajouter un commentaire",
                                        maxLines: 6,
                                        controller: commentController,
                                        onChange: (value) {
                                          commentController.text = value;
                                          getCtx()!.read<SurveyCubit>().addAbsentOfActivity(
                                              name: parcelCadastral.name ?? "",
                                              text: value,
                                              isAbsentOfEconomicActivity: "Yes",
                                            status: "Visitée"
                                          );
                                        }
                                    ),
      
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: buildAttachmentSection(
                                            isTab: DeviceType.isTablet(context),
                                            files: context.read<SurveyCubit>().state.absentOfActivity?.files,
                                            onRemove: (index) {
                                              getCtx()!.read<SurveyCubit>().removeAbsentOfActivityFiles(index);
                                            },
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                            left: Responsive.padding(context, 1),
                                            top: 8.0,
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
                                                content: Text(tr("cancelWarningMessage"), style: getTextTheme(context).bodyLarge?.copyWith(
                                                    fontSize: DeviceType.isTablet(context) ?22 : null)),
                                                actions: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                                                  fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2 : 3)
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 10),
                                                      Expanded(
                                                        child: MyButton(
                                                          borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                                          gradient: const LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                                                          borderColor: ColorHelper.buttonBrown,
                                                          onPressed: () {
                                                            Navigator.pop(dialogContext);
                                                            back();
                                                          },
                                                          child: Padding(
                                                            padding: EdgeInsets.all(Responsive.fontSize(context, 1)),
                                                            child: Text(
                                                              tr("discardChanges"),
                                                              style: getTextTheme(context).bodyLarge?.copyWith(
                                                                  color: ColorHelper.white,
                                                                  fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ?2 :3)
                                                              ),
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

                                          String errorMessage = "";
      
                                          await getCtx()!.read<SurveyCubit>().addAbsentOfActivity();
      
                                          if ((state.absentOfActivity?.files ?? []).isEmpty ||
                                              (state.absentOfActivity?.detail?.details ?? "").isEmpty) {
                                            errorMessage = "${tr("pleaseAddAllRequiredField")}/${tr("files")}";
                                            isValid = false;
                                          }
      
                                          if (!isValid) {
                                            toast(context, errorMessage, isError: true);
                                            return;
                                          }
      
                                     await getCtx()!.read<SurveyCubit>().createAbsentOfActivityDetails(parcelCadastral);
      
                                   },
                                     areAllFieldsFilled:true  )
                               ],
                             ),
                           )
      
                          ],
                        ),
                          if (state.createAbsentOfActivityState == ProcessState.loading)
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.3),
                                child: Center(
                                  child: buildLoader(context), // your loader widget
                                ),
                              ),
                            ),
                      ],
                    ),
                  );
                }
              )
      
          ),
        ),
      ),
    );
  }
}