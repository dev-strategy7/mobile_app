// aimport 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:REPAE/helper/responsive_helper.dart';
// import 'dart:io';
// import 'package:video_player/video_player.dart';
//
// class FilePickerWidget extends StatefulWidget {
//   const FilePickerWidget({super.key});
//
//   @override
//   _FilePickerWidgetState createState() => _FilePickerWidgetState();
// }
//
// class _FilePickerWidgetState extends State<FilePickerWidget> {
//   List<PlatformFile>? pickedFiles;
//   Map<String, VideoPlayerController?> videoControllers = {};
//
//   // Pick multiple files
//   Future<void> pickFiles() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'png', 'jpeg', 'mp4', 'pdf', 'doc', 'docx'],
//     );
//
//     if (result != null) {
//       setState(() {
//         // If files have already been picked, append the new ones
//         if (pickedFiles != null && pickedFiles!.isNotEmpty) {
//           pickedFiles!.addAll(result.files);
//         } else {
//           // If no files were picked before, simply assign the new files
//           pickedFiles = result.files;
//         }
//         _initVideoControllers();
//       });
//     }
//   }
//
//   // Initialize Video Controllers for video files
//   void _initVideoControllers() {
//     videoControllers.forEach((_, controller) {
//       controller?.dispose(); // Dispose of old controllers
//     });
//     videoControllers.clear();
//
//     for (var file in pickedFiles ?? []) {
//       if (file.extension == 'mp4') {
//         final filePath = file.path;
//         if (filePath != null) {
//           videoControllers[filePath] = VideoPlayerController.file(File(filePath))
//             ..initialize().then((_) {
//               setState(() {}); // Rebuild when video is initialized
//             });
//         }
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     // Dispose all video controllers
//     videoControllers.forEach((_, controller) {
//       controller?.dispose();
//     });
//     super.dispose();
//   }
//
//   // Filter files by type for each tab
//   List<PlatformFile> getFilesByType(String type) {
//     switch (type) {
//       case 'Videos':
//         return pickedFiles?.where((file) => file.extension == 'mp4').toList() ?? [];
//       case 'Photos':
//         return pickedFiles?.where((file) => ['jpg', 'jpeg', 'png'].contains(file.extension)).toList() ?? [];
//       case 'Others':
//         return pickedFiles?.where((file) => !['mp4', 'jpg', 'jpeg', 'png'].contains(file.extension)).toList() ?? [];
//       default:
//         return [];
//     }
//   }
//
//   // Build UI for displaying files
//   Widget _buildFileList(List<PlatformFile> files) {
//     if (files.isEmpty) return  Center(child: Text(tr("noFile")));
//
//     return ListView.builder(
//       shrinkWrap: true,
//       itemCount: files.length,
//       itemBuilder: (context, index) {
//         final file = files[index];
//         final filePath = file.path;
//         final extension = file.extension;
//
//         if (filePath == null) return const Text("Invalid file");
//
//         return Padding(
//           padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4),vertical: Responsive.padding(context, 2)),
//           child: ListTile(
//             contentPadding: EdgeInsets.all(Responsive.padding(context, 2)),
//             shape: RoundedRectangleBorder(side: BorderSide(color: Colors.black),borderRadius: BorderRadius.circular(Responsive.padding(context, 4))),
//             leading: _buildFilePreview(filePath, extension),  // Helper method for file previews
//             title: Text(file.name),
//             trailing: IconButton(
//               icon: const Icon(Icons.clear, color: Colors.red), // Cross icon button
//               onPressed: () {
//                 setState(() {
//                   pickedFiles?.remove(files[index]);
//
//                 });
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
// // Helper method to build file preview
//   Widget _buildFilePreview(String filePath, String? extension) {
//     if (['jpg', 'jpeg', 'png'].contains(extension)) {
//       // Display image preview
//       return Image.file(
//         File(filePath),
//         width: 60,
//         height: 60,
//         fit: BoxFit.cover,
//       );
//     } else if (extension == 'mp4') {
//       // Display video preview
//       final videoController = videoControllers[filePath];
//       return videoController != null && videoController.value.isInitialized
//           ? SizedBox(
//         width: 60,
//         height: 60,
//         child: AspectRatio(
//           aspectRatio: videoController.value.aspectRatio,
//           child: VideoPlayer(videoController),
//         ),
//       )
//           : const CircularProgressIndicator();
//     } else {
//       // Display document icon for other file types
//       return const Icon(Icons.insert_drive_file);
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 3,
//       child: SafeArea(
//         child: Stack(alignment: Alignment.bottomRight,
//           children: [
//             SizedBox(
//               height: Responsive.screenH(context, 70),
//               child: Column(
//                 children: [
//                    TabBar(
//                     tabs: [
//                       Tab(text: tr("videos")),
//                       Tab(text: tr('photos')),
//                       Tab(text: tr('others')),
//                     ],
//                    ),
//                   Expanded(
//                     child: TabBarView(
//                         children: [
//                           _buildFileList(getFilesByType('Videos')),
//                           _buildFileList(getFilesByType('Photos')),
//                           _buildFileList(getFilesByType('Others')),
//                         ],
//                       ),
//                   ),
//                 ],
//               ),
//             ),
//             Padding(
//               padding:  EdgeInsets.all(Responsive.padding(context, 2)),
//               child: FloatingActionButton(onPressed: (){
//                 pickFiles();
//               },child: Icon(Icons.add),),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
