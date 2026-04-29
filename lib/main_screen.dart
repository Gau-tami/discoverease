import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home_page.dart';
import 'trip_list_page.dart';
import 'profile_page.dart';
import 'bookings_page.dart';
import 'theme.dart';

class MainScreen extends StatefulWidget {
  final int startIndex;

  const MainScreen({super.key, this.startIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // ---------------- AUTH ----------------
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ---------------- STATE ----------------
  late int _selectedIndex;

  // ---------------- PAGES (MOBILE ORDER) ----------------
  final List<Widget> _mobilePages = const [
    HomePage(),
    TripListPage(),
    BookingsPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.startIndex;
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 800; // breakpoint for desktop/tablet

    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        title: Text(
          'DiscoverEase',
          style: AppTextStyles.headingM.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
      ),

      // ---------------- DRAWER (MOBILE ONLY) ----------------
      drawer: isWide ? null : _buildDrawer(user),

      // ---------------- BODY ----------------
      body: Row(
        children: [
          // Side navigation for wide screens
          if (isWide) _buildSideNav(user),

          // Main content
          Expanded(
            child: SafeArea(
              child: IndexedStack(
                index: _selectedIndex,
                children: _mobilePages,
              ),
            ),
          ),
        ],
      ),

      // ---------------- BOTTOM NAV (MOBILE ONLY) ----------------
      bottomNavigationBar: isWide ? null : _buildBottomNav(),
    );
  }

  // =========================== DRAWER ===========================
  Widget _buildDrawer(User? user) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: AppColors.surfaceAlt),
              accountName: Text(user?.displayName ?? 'Guest'),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Text(
                  (user?.displayName?.isNotEmpty ?? false)
                      ? user!.displayName![0]
                      : 'G',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            _drawerTile(Icons.home_outlined, 'Home', 0),
            _drawerTile(Icons.calendar_month_outlined, 'Trips', 1),
            _drawerTile(Icons.book_online_outlined, 'Bookings', 2),
            const Divider(),
            _drawerTile(Icons.person_outline, 'Profile', 3),
            const Spacer(),

            // ---------------- LOGOUT ----------------
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: const Text('Logout'),
              onTap: () async => await _auth.signOut(),
            ),
          ],
        ),
      ),
    );
  }

  ListTile _drawerTile(IconData icon, String title, int index) {
    final selected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.primaryDark : null),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? AppColors.primaryDark : AppColors.textPrimary,
        ),
      ),
      selected: selected,
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context); // close drawer
      },
    );
  }

  // =========================== SIDE NAV (DESKTOP) ===========================
  Widget _buildSideNav(User? user) {
    return Container(
      width: 260,
      color: AppColors.surfaceAlt,
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary,
            child: Text(
              user?.displayName?.substring(0, 1) ?? 'G',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _sideNavTile(Icons.home_outlined, 'Home', 0),
                _sideNavTile(Icons.calendar_month_outlined, 'Trips', 1),
                _sideNavTile(Icons.book_online_outlined, 'Bookings', 2),
                _sideNavTile(Icons.person_outline, 'Profile', 3),
              ],
            ),
          ),

          // ---------------- LOGOUT BUTTON ----------------
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout_outlined),
              label: const Text('Logout'),
              onPressed: () async => await _auth.signOut(),
            ),
          ),
        ],
      ),
    );
  }

  ListTile _sideNavTile(IconData icon, String title, int idx) {
    final selected = _selectedIndex == idx;
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? AppColors.primaryDark : AppColors.textPrimary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? AppColors.primaryDark : AppColors.textPrimary,
        ),
      ),
      selected: selected,
      onTap: () => setState(() => _selectedIndex = idx),
    );
  }

  // =========================== BOTTOM NAV (MOBILE) ===========================
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      backgroundColor: AppColors.primaryDark,
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.textOnDark.withOpacity(0.6),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined), label: 'Trips'),
        BottomNavigationBarItem(
            icon: Icon(Icons.book_online_outlined), label: 'Bookings'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}
