import 'package:flutter/material.dart';
import 'package:survey_app/view/profile_screen.dart';

import 'home_screen.dart';
import 'survey_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  // List of widgets for each screen/tab
  final List<Widget> _screens = [
    const HomeScreen(),
    const SurveyScreen(),
    const ProfileScreen(),
  ];

  // Update the current index when tapping on a BottomNavigationBarItem
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    if(index==1){

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Survey App"),
      ),
      body: _screens[_currentIndex], // Display the current screen
      bottomNavigationBar: BottomNavigationBar(
       selectedItemColor: Theme.of(context).primaryColor,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.add_chart_sharp),
            label: 'Surveys',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}