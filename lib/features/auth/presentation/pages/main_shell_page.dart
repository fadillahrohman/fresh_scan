import 'package:flutter/material.dart';

import '../components/bottom_nav_bar.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'settings_page.dart';


class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  static final ValueNotifier<int> selectedTab = ValueNotifier<int>(0);

  static void goToTab(BuildContext context, int index) {
    selectedTab.value = index;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  static const _tabs = <Widget>[
    HomePage(),
    HistoryPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    MainShellPage.selectedTab.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MainShellPage.selectedTab,
      builder: (context, index, _) {
        return Scaffold(
          body: IndexedStack(index: index, children: _tabs),
          bottomNavigationBar: BottomNavBar(
            currentIndex: index,
            onTap: (i) => MainShellPage.selectedTab.value = i,
          ),
        );
      },
    );
  }
}