import 'dart:collection';
import 'dart:io';

import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_compress/video_compress.dart';

import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';

class CameraScreen extends StatefulWidget {
  CameraScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("appointmentForm")) {
        isIdentity = args["appointmentForm"];
      }
    }
  }
  bool isIdentity = false;
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  bool _isRecording = false;
  String? _videoPath;

  @override
  void initState() {
    super.initState();
    _setPreferredOrientations();
    _initializeCamera();
  }

  void _setPreferredOrientations() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp, // Force app to stay in portrait mode
    ]);
  }

  Future<void> _initializeCamera() async {
    cameras = await availableCameras();
    _controller = CameraController(
      cameras![0],
      ResolutionPreset.high,
      enableAudio: true,
    );

    await _controller!.initialize();
    await _controller!.lockCaptureOrientation(
        DeviceOrientation.portraitUp); // Lock camera to portrait

    if (mounted) setState(() {});
  }

  Future<void> _capturePhoto() async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      XFile file = await _controller!.takePicture();
      await file.saveTo(filePath);

      // Convert to PlatformFile
      PlatformFile platformFile = PlatformFile(
        name: file.name,
        path: filePath,
        size: await File(filePath).length(),
      );

      // Add to platformFiles list
      if (widget.isIdentity) {
        getCtx()!.read<SurveyCubit>().state.identityUserCameraData = [
          platformFile
        ];
      } else {
        getCtx()!.read<SurveyCubit>().state.userCameraData = [platformFile];
      }
      // Close camera
      Navigator.pop(context);
    } catch (e) {
      print("Error capturing photo: $e");
    }
  }

  Future<void> _recordVideo() async {
    if (_isRecording) {
      XFile videoFile = await _controller!.stopVideoRecording();
      setState(() => _isRecording = false);
      _videoPath = videoFile.path;
      // Compress the video
      print('before compress ${DateTime.now()}');
      showLoader(context);
      final compressedVideo = await _compressVideo(_videoPath!);
      hideLoading(context);
      print('after compress ${DateTime.now()}');

      String finalPath = compressedVideo?.path ?? _videoPath!;

      // Convert to PlatformFile
      PlatformFile platformFile = PlatformFile(
        name: videoFile.name,
        path: finalPath,
        size: await File(finalPath).length(),
      );

      if (widget.isIdentity) {
        getCtx()!.read<SurveyCubit>().state.identityUserCameraData = [
          platformFile
        ];
      } else {
        getCtx()!.read<SurveyCubit>().state.userCameraData = [platformFile];
      }
      // Close camera
      Navigator.pop(context);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';

      await _controller!.startVideoRecording();
      setState(() => _isRecording = true);
    }
  }

  Future<MediaInfo?> _compressVideo(String videoPath) async {
    return await VideoCompress.compressVideo(
      videoPath,
      quality: VideoQuality.MediumQuality,
      deleteOrigin: true,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 10)),
      child: Scaffold(
        backgroundColor: ColorHelper.biege,
        appBar: AppBar(backgroundColor: ColorHelper.biege),
        body: _controller == null || !_controller!.value.isInitialized
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: RotatedBox(
                      // Fix preview orientation
                      quarterTurns:
                          _controller!.description.sensorOrientation == 180
                              ? 3
                              : 4,
                      child: CameraPreview(_controller!),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.camera_alt),
                        iconSize: Responsive.boxH(
                            context, 6), // Set the desired size here
                        onPressed: _capturePhoto,
                      ),
                      SizedBox(
                        width: Responsive.padding(context, 8),
                      ),
                      IconButton(
                        icon: Icon(_isRecording ? Icons.stop : Icons.videocam),
                        iconSize: Responsive.boxH(
                            context, 6), // Set the desired size here
                        onPressed: _recordVideo,
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
