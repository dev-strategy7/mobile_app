import 'package:REPAE/view/reporting_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import 'package:hive_flutter/adapters.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/view/profile_screen.dart';
import 'home_screen.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // Keep HomeScreen and ProfileScreen alive, but recreate ReportingScreen
  late final Widget _homeScreen;
  late final Widget _profileScreen;

  // Use a key to force ReportingScreen to rebuild
  Key _reportingScreenKey = UniqueKey();

  @override
  void initState() {
    super.initState();

    // Initialize screens that should stay alive
    _homeScreen = HomeScreen();
    _profileScreen = const ProfileScreen();

    print('DashboardScreen initialized');
  }

  // Method to rebuild ReportingScreen
  void _rebuildReportingScreen() {
    setState(() {
      _reportingScreenKey = UniqueKey(); // Force rebuild with new key
    });
    print('ReportingScreen will be rebuilt');
  }

  // Update the current index when tapping on a BottomNavigationBarItem
  void _onTabTapped(int index) async {
    print('Tab tapped: $index (previous: $_currentIndex)');

    // If switching to reports tab, rebuild it
    if (index == 1) {
      _rebuildReportingScreen();

      // Your existing report logic
      String formattedStartDate = "";
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator'
          ? getCtx()?.read<AuthCubit>().state.userData?.data?.name
          : getCtx()?.read<AuthCubit>().state.userData?.data?.email;
       getCtx()!.read<SurveyCubit>().showReportMenu(
          user,
          formattedStartDate,
          formattedEndDate);
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
        appBar: AppBar(
          title: Wrap(
            spacing: Responsive.padding(context, 5),
            children: [
              Image.asset(
                'assets/images/logo2.png',
                fit: BoxFit.cover,
                height: Responsive.boxH(context, 4),
              ),
              Image.asset(
                'assets/images/logo1.png',
                fit: BoxFit.cover,
                height: Responsive.boxH(context, 4),
              ),
              Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                height: Responsive.boxH(context, 4),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(
                right: Responsive.boxW(getCtx()!, 2),
              ),
              child: PopupMenuButton<Map<String, String>>(
                onSelected: (Map<String, String> locale) {
                  context.setLocale(
                      Locale(locale['languageCode']!, locale['countryCode']!));
                },
                itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<Map<String, String>>>[
                  PopupMenuItem<Map<String, String>>(
                    value: {'languageCode': 'en', 'countryCode': 'US'},
                    child: Text('English'),
                  ),
                  PopupMenuItem<Map<String, String>>(
                    value: {'languageCode': 'fr', 'countryCode': 'FR'},
                    child: Text('Français'),
                  ),
                ],
                child: const Icon(
                  Icons.translate,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),

        // IndexedStack with selective rebuilding
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _homeScreen,      // Index 0 - Map screen (stays alive)
            ReportingScreen(key: _reportingScreenKey), // Index 1 - Rebuilds every time
            _profileScreen,   // Index 2 - Stays alive
          ],
        ),

        bottomNavigationBar: SizedBox(
          height: MediaQuery.of(context).size.shortestSide > 600 ? 130 : 80,
          child: BottomNavigationBar(
            backgroundColor: ColorHelper.biege,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: ColorHelper.editIcon,
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            selectedLabelStyle: TextStyle(
              fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.5 : 3),
              fontWeight: FontWeight.bold,
            ),
            enableFeedback: false,
            unselectedLabelStyle: TextStyle(
              fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.3 : 3),
              fontWeight: FontWeight.bold,
            ),
            items: [
              BottomNavigationBarItem(
                activeIcon: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 25.sp, vertical: 5.sp),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30.r),
                        color: ColorHelper.biege3),
                    child: Icon(
                      Icons.location_pin,
                      size: Responsive.boxH(context, 3.5),
                      color: ColorHelper.editIcon,
                    )),
                icon: Icon(
                  Icons.location_pin,
                  size: Responsive.boxH(context, 3.5),
                  color: ColorHelper.editIcon,
                ),
                label: tr("surveys"),
              ),
              BottomNavigationBarItem(
                activeIcon: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 25.sp, vertical: 5.sp),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30.r),
                        color: ColorHelper.biege3),
                    child: Icon(
                      Icons.edit_outlined,
                      size: Responsive.boxH(context, 3.5),
                      color: ColorHelper.editIcon,
                    )),
                icon: Icon(
                  Icons.edit_outlined,
                  size: Responsive.boxH(context, 3.5),
                  color: ColorHelper.editIcon,
                ),
                label: tr("reports"),
              ),
              BottomNavigationBarItem(
                activeIcon: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 25.sp, vertical: 5.sp),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30.r),
                        color: ColorHelper.biege3),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: Responsive.boxH(context, 3.5),
                      color: ColorHelper.editIcon,
                    )),
                icon: Icon(
                  Icons.person_outline_rounded,
                  size: Responsive.boxH(context, 3.5),
                  color: ColorHelper.editIcon,
                ),
                label: tr("profile"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}