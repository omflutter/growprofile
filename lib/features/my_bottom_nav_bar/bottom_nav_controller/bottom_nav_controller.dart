import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../history_screen/view/history_screen.dart';
import '../../home_screen/view/home_screen.dart';
import '../../settings_screen/view/settings_screen.dart';
import '../../store_screen/view/store_screen.dart';

final navigationBarProvider = ChangeNotifierProvider((ref) {
  return BottomNavBarController();
});

class BottomNavBarController extends ChangeNotifier {
  BottomNavBarController();

  //////change the current pages ////
  int selectedIndex = 0;
  final List<Widget> widgetOptions = <Widget>[
    const HomeScreen(),
    const HistoryScreen(),
    const StoreScreen(),
    const SettingsScreen(),
  ];

  void onItemTapped(int index) {
    selectedIndex = index;
    notifyListeners();
  }
}
