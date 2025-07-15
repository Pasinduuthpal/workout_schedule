import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
//import '../theme/app_theme.dart';
import 'tabs/workouts_tab.dart';
import 'tabs/weight_tracker_tab.dart';
import 'tabs/progress_tab.dart';
import 'tabs/settings_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final TabController _tabController;

  final List<Widget> _tabs = [
    const WorkoutsTab(),
    const WeightTrackerTab(),
    const ProgressTab(),
    const SettingsTab(),
  ];

  final List<String> _tabTitles = [
    'Workouts',
    'Weight Tracker',
    'Progress',
    'Settings',
  ];

  final List<IconData> _tabIcons = [
    Icons.fitness_center,
    Icons.monitor_weight,
    Icons.show_chart,
    Icons.settings,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _currentIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _tabs[_currentIndex],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            _tabController.animateTo(index);
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey.shade600,
        showUnselectedLabels: true,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: List.generate(_tabTitles.length, (index) {
          return BottomNavigationBarItem(
            icon: Icon(_tabIcons[index]),
            label: _tabTitles[index],
          );
        }),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    // Only show FAB on specific tabs where it makes sense
    if (_currentIndex == 1) {
      return FloatingActionButton(
            onPressed: () {
              // Use the static method from WeightTrackerTab to show the dialog
              WeightTrackerTab.showAddEntryDialog(context);
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            child: const Icon(Icons.add),
          )
          .animate()
          .scale(duration: 300.ms, delay: 300.ms, curve: Curves.easeOut)
          .fadeIn(duration: 300.ms, delay: 300.ms, curve: Curves.easeOut);
    }
    return const SizedBox.shrink();
  }
}
