import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/nav_controller.dart';
import 'home/home_screen.dart';
import 'create/create_post_screen.dart';
import 'profile/profile_screen.dart';
import 'suvarnam/suvarnam_info_screen.dart';

class MainScreen extends StatelessWidget {
  MainScreen({super.key});

  final NavigationController _navController = Get.find<NavigationController>();

  final List<Widget> _screens = [
    const HomeScreen(),
    const CreatePostScreen(),
    const SuvarnamInfoScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => _screens[_navController.selectedIndex.value]),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: _navController.selectedIndex.value,
            onTap: _navController.changeTab,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Create'),
              BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Suvarnam'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
            ],
          )),
    );
  }
}
