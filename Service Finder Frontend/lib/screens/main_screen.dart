import 'package:flutter/material.dart';
import 'package:cat_image_app/screens/chat_screen.dart';
import 'profile_tab.dart';
import 'settings_tab.dart';
import '../widgets/custom_bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String userEmail;

  const MainScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  late final List<Widget> tabs;

  @override
  void initState() {
    super.initState();
    tabs = [
      ChatScreen(userId: widget.userId),
      ProfileTab(name: widget.userName, email: widget.userEmail),
      const SettingsTab(),
    ];
  }

  void _onTabSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: tabs,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: selectedIndex,
        onItemTapped: _onTabSelected,
      ),
    );
  }
}
