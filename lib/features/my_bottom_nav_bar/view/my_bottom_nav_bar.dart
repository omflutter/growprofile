import 'package:back_button_interceptor/back_button_interceptor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:growprofile/features/my_bottom_nav_bar/bottom_nav_controller/bottom_nav_controller.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class MyBottomNavigationBar extends ConsumerStatefulWidget {
  static const routeName = '/MyBottomNavigationBar';

  const MyBottomNavigationBar({Key? key}) : super(key: key);

  @override
  ConsumerState<MyBottomNavigationBar> createState() =>
      _MyBottomNavigationBarState();
}

class _MyBottomNavigationBarState extends ConsumerState<MyBottomNavigationBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    BackButtonInterceptor.add(myInterceptor);
  }

  @override
  void dispose() {
    _animationController.dispose();
    BackButtonInterceptor.remove(myInterceptor);
    super.dispose();
  }

  Future<bool> myInterceptor(
      bool stopDefaultButtonEvent, RouteInfo info) async {
    print("BackButtonInterceptor: Checking if can pop");

    // Check if there are pages on the stack to pop (from other routes pushed on top)
    if (Navigator.of(context).canPop()) {
      print("BackButtonInterceptor: Can pop, letting system handle it");
      return false; // Let the system handle the back button (pop the current route)
    }

    // Get the navigation controller
    final navController = ref.read(navigationBarProvider);

    print(
        "BackButtonInterceptor: selectedIndex: ${navController.selectedIndex}");

    if (navController.selectedIndex != 0) {
      // If not on Home tab, go to Home tab
      print("BackButtonInterceptor: Switching to Home tab");
      navController.onItemTapped(0);
      return true; // Stop default back button event
    } else {
      // If on Home tab, show Exit Dialog
      print("BackButtonInterceptor: Showing Exit Dialog");
      if (context.mounted) {
        showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit App'),
            content: const Text('Are you sure you want to exit?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        ).then((shouldExit) {
          if (shouldExit == true) {
            SystemNavigator.pop();
          }
        });
      }
      return true; // Stop default back button event
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider to rebuild when selectedIndex changes
    final navController = ref.watch(navigationBarProvider);

    return Scaffold(
      body: navController.widgetOptions.elementAt(navController.selectedIndex),
      bottomNavigationBar: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, (1 - _animationController.value) * 100),
            child: child,
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                blurRadius: 15,
                color: Colors.black.withOpacity(0.1),
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: BottomNavigationBar(
              currentIndex: navController.selectedIndex,
              onTap: (index) {
                // No need for setState since the provider notifies listeners
                ref.read(navigationBarProvider).onItemTapped(index);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.black,
              unselectedItemColor: Colors.grey,
              selectedLabelStyle: MyTextStyle.smallMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
              unselectedLabelStyle: MyTextStyle.smallMedium.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 13.sp,
              ),
              elevation: 0,
              items: [
                _buildNavItem(
                    Icons.home, 'Home', 0, navController.selectedIndex),
                _buildNavItem(Icons.work_history, 'History', 1,
                    navController.selectedIndex),
                _buildNavItem(Icons.shopping_cart, 'Store', 2,
                    navController.selectedIndex),
                _buildNavItem(
                    Icons.settings, 'Settings', 3, navController.selectedIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      IconData icon, String label, int index, int selectedIndex) {
    final isSelected = index == selectedIndex;

    return BottomNavigationBarItem(
      icon: Container(
        padding: EdgeInsets.symmetric(vertical: 0.8.h, horizontal: 2.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[200] : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border:
              isSelected ? Border.all(color: Colors.black, width: 1.5) : null,
        ),
        child: Icon(
          icon,
          size: 3.h,
        ),
      ),
      label: label,
    );
  }
}
