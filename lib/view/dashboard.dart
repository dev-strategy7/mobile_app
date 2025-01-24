import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/view/new_screen.dart';
import 'package:REPAE/view/profile_screen.dart';
import 'home_screen.dart';
import 'survey_screen.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

  }

  // List of widgets for each screen/tab
   final List<Widget> _screens = [
    const HomeScreen(),
          NewScreen(),
          SurveyScreen(),
    const ProfileScreen(),
  ];


  // Update the current index when tapping on a BottomNavigationBarItem
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    // if(!checkRole()){
    //   if(index==1){
    //     getCtx()!.read<SurveyCubit>().state.currentFilter=[["status", "in", ["complété"]]];
    //     getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
    //   }
    // }
    // else{
      if(index==1){
        getCtx()!.read<SurveyCubit>().state.currentFilter=[["status", "in", ["À faire"]]];
        getCtx()!.read<SurveyCubit>().getCadastralSurveyData( );
      }
      else if(index==2){
        getCtx()!.read<SurveyCubit>().state.currentFilter=[["status", "in", ["complété"]]];
        getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
      }
    // }

  }

  // checkRole(){
  //   if(getCtx()!.read<AuthCubit>().state.userData?.data?.name=="Administrator")return true;
  //   var roles= getCtx()!.read<AuthCubit>().state.userData?.data?.roles??[];
  //   for(var role in roles){
  //     var userRole=role.role;
  //     if(userRole=="Investigator" || userRole=="Investigator Assessment Agent" ){
  //       return true;
  //     }
  //   }
  //   return false;
  // }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Wrap(
          spacing: Responsive.padding(context, 5),
          children: [
            Image.asset(
              'assets/images/logo2.png', // Path to your first image
              fit: BoxFit.cover,
              height: 40,
            ),
            Image.asset(
              'assets/images/logo1.png', // Path to your second image
              fit: BoxFit.cover,
              height: 40,
            ),
            Image.asset(
              'assets/images/logo.png', // Path to your third image
              fit: BoxFit.cover,
              height: 40,
            ),
          ],
        ),
        actions: [
          Padding(
            padding:  EdgeInsets.only(right:  Responsive.boxW(getCtx()!, 2),),
            child: PopupMenuButton<Map<String, String>>(
              onSelected: (Map<String, String> locale) {
                context.setLocale(Locale(locale['languageCode']!, locale['countryCode']!));
                context
                    .read<AuthCubit>()
                    .changeLanguage(locale['languageCode']);
              },
              itemBuilder: (BuildContext context) => const <PopupMenuEntry<Map<String, String>>>[
                 PopupMenuItem<Map<String, String>>(
                  value:  {'languageCode': 'en', 'countryCode': 'US'},
                  child: Text('English'),
                ),
                 PopupMenuItem<Map<String, String>>(
                  value:  {'languageCode': 'fr', 'countryCode': 'FR'},
                  child: Text('Français'),
                ),
              ],
              child: const Icon(Icons.translate,color: Colors.black,),
            ),
          ),
        ],
      ),
      body:_screens[_currentIndex],
      // BlocBuilder<AuthCubit, AuthState>(
      //   // buildWhen: (oldState,newState){
      //   //   var oldData=oldState.userData?.data?.name;
      //   //   var newData=newState.userData?.data?.name;
      //   //   return oldData!=newData;
      //   // },
      //   builder: (context,state) {
      //
      //     if(!checkRole()){
      //       _screens = [
      //         const HomeScreen(),
      //         SurveyScreen(),
      //         const ProfileScreen(),
      //       ];
      //
      //     }
      //     else{
      //       _screens=[
      //         const HomeScreen(),
      //         NewScreen(),
      //         SurveyScreen(),
      //         const ProfileScreen(),
      //       ];
      //     }
      //     print("printing the current screens");
      //     print(getCtx()!.read<AuthCubit>().state.userData?.data?.name);
      //     print(checkRole());
      //     print(_screens);
      //     return _screens[_currentIndex];
      //
      //   }
      // ),
          bottomNavigationBar: SizedBox(
          height: MediaQuery.of(context).size.shortestSide > 600 ? 80 : 70, // Custom height for tablets
        child: BottomNavigationBar(
        backgroundColor: ColorHelper.white,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items:  [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: tr("home"),
          ),

          // if(checkRole())
          BottomNavigationBarItem(
              icon: const Icon(Icons.edit),
              label: tr("followUps"),
            ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.add_chart_sharp),
            label: tr("surveys"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: tr("profile"),
          ),
        ],
      ),
    ),

    // Display the current screen
    );
  }
}