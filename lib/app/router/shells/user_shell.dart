import 'package:flutter/material.dart';
import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/app/router/coordinators/user_coordinator.dart';
import 'package:ticklearn_app/features/user/home/presentation/widgets/drawer.dart';

class UserShell extends StatefulWidget {
  const UserShell({
    super.key,
    required this.matchedLocation,
    required this.child,
  });

  // keep matchedLocation so tab index stays correct
  final String matchedLocation;
  final Widget child;

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _nav = const UserNavCoordinator();

  int _indexFromLocation(String location) {
    if (location.startsWith('/u/home')) return 0;
    if (location.startsWith('/u/notification')) return 1;
    if (location.startsWith('/u/ownQuiz')) return 2;
    if (location.startsWith('/u/profile')) return 3;
    return 0;
  }

  void _goToTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        _nav.goHome(context);
        break;
      case 1:
        _nav.goNotification(context);
        break;
      case 2:
        _nav.goOwnQuiz(context);
        break;
      case 3:
        _nav.goProfile(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // use widget.matchedLocation (don’t compute from context)
    final currentIndex = _indexFromLocation(widget.matchedLocation);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const HomeDrawer(),
      body: widget.child,

      // bottom nav stays global & consistent
      bottomNavigationBar: BottomNavigationBar(
        landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
        backgroundColor: AppColors.ticklearnAppBar,
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: AppColors.bottomNavigationIcon,
        currentIndex: currentIndex,
        onTap: (i) => _goToTab(context, i),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        iconSize: 42,
        selectedFontSize: 8.0,
        unselectedFontSize: 8.0,
        items: const [
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('assets/images/home.png'), size: 33),
            label: '',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: ''),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('assets/images/own_quiz.png'), size: 33),
            label: '',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}
