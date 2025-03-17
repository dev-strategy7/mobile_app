// import 'package:REPAE/view/home_screen.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import '../bloc/survey_cubit.dart';
// import '../service/connectivity_service.dart';
// import '../widgets/common_sortFilter_widget.dart';
// import 'new_screen.dart';
//
// class HomeCadastral extends StatefulWidget {
//   const HomeCadastral({super.key});
//
//   @override
//   State<HomeCadastral> createState() => _HomeCadastralState();
// }
//
// class _HomeCadastralState extends State<HomeCadastral> {
//   bool hasInternet = false;
//   DraggableScrollableController _controller = DraggableScrollableController();
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = DraggableScrollableController();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_controller.isAttached) {
//         _controller.animateTo(0.0, duration: Duration(milliseconds: 300), curve: Curves.easeOut);
//       }
//     });
//     checkInternet();
//   }
//
//   checkInternet() async {
//     List<ConnectivityResult> connectivityStatus =
//         await ConnectivityService().getConnectivityStatus();
//
//     if (connectivityStatus.contains(ConnectivityResult.none)) {
//       hasInternet = false;
//     } else {
//       hasInternet = true;
//     }
//   }
//   void _hideBottomSheet() {
//     if (_controller.isAttached) {
//       _controller.animateTo(
//         0.1, // Collapse to initial position
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     }
//   }
//
//
//   void _swipeHideBottomSheet() {
//     if (_controller.isAttached) {
//       _controller.animateTo(
//         0.1, // Collapse to initial position
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     }
//   }
//
//   void _showBottomSheet() {
//     if (_controller.isAttached) {
//       _controller.animateTo(
//         0.8, // Expand to max height
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<SurveyCubit, SurveyState>(
//       builder: (context, state) {
//         return Scaffold(
//           body: Stack(
//             children: [
//               HomeScreen(),
//               /// Gesture Detector to Close Bottom Sheet When Tapping Outside
//               // Positioned.fill(
//               //   child: GestureDetector(
//               //     behavior: HitTestBehavior.translucent,
//               //     onTap: () => _hideBottomSheet(),
//               //     child: Container(),
//               //   ),
//               // ),
//
//               /// Draggable Scrollable Bottom Sheet
//               GestureDetector(
//                 onVerticalDragUpdate: (details) {
//                   if (details.primaryDelta! < -5) {
//                     _showBottomSheet(); // Detect swipe up
//                   } else if (details.primaryDelta! > 5) {
//                     _swipeHideBottomSheet(); // Detect swipe down
//                   }
//                 },
//                 child: DraggableScrollableSheet(
//                   controller: _controller, // Attach the controller here
//                   snapAnimationDuration: Duration(milliseconds: 500),
//                   snap: true,
//                   initialChildSize: 0.1, // Start at 20% height
//                   minChildSize: 0.1, // Minimum collapsed size
//                   maxChildSize: 0.8, // Maximum expanded size
//                   builder: (context, scrollController) {
//                     return Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//                         boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black26)],
//                       ),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//
//                           /// Content that scrolls inside the bottom sheet
//                           Expanded(
//                             child: NewScreen(connectivityStatus:hasInternet,scrollController: scrollController),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//
//               /// BlocBuilder to ensure sortFilter updates when state changes
//               sortFilter(
//                 filter: [
//                   [
//                     "status",
//                     "in",
//                     ["À faire"]
//                   ]
//                 ],
//                 connectivityStatus: hasInternet,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
