import 'package:flutter/material.dart';

import 'package:badges/badges.dart' as badges;

// Import des écrans
import '../screens/citizen/dashboard_screen.dart';
import '../screens/citizen/alert_history_screen.dart';
import '../screens/citizen/notifications_screen.dart';
import '../screens/citizen/new_alert_screen.dart';
import '../screens/citizen/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _unreadNotifications = 3;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Liste des écrans avec leurs titres et icônes (notifications et profil retirés du bottom nav)
  final List<Map<String, dynamic>> _screens = [
    {
      'screen': const DashboardScreen(),
      'title': 'Tableau de bord',
      'icon': Icons.dashboard_outlined,
      'activeIcon': Icons.dashboard,
    },
    {
      'screen': const AlertHistoryScreen(),
      'title': 'Alertes',
      'icon': Icons.list_alt_outlined,
      'activeIcon': Icons.list_alt,
    },
    {
      'screen': const NewAlertScreen(),
      'title': 'Nouvelle alerte',
      'icon': Icons.add_circle_outline,
      'activeIcon': Icons.add_circle,
    },
  ];

  // Écrans additionnels accessibles via le drawer
  late final Map<String, dynamic> _notificationsScreen = {
    'screen': const NotificationsScreen(),
    'title': 'Notifications',
    'icon': Icons.notifications_outlined,
    'activeIcon': Icons.notifications,
  };

  late final Map<String, dynamic> _profileScreen = {
    'screen': const ProfileScreen(),
    'title': 'Profil',
    'icon': Icons.person_outline,
    'activeIcon': Icons.person,
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    
    setState(() {
      _selectedIndex = index;
      _animationController.reset();
      _animationController.forward();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AlerteCico',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevation: 2,
        actions: [
          IconButton(
            icon: badges.Badge(
              position: badges.BadgePosition.topEnd(top: -10, end: -12),
              badgeContent: Text(
                _unreadNotifications > 9 ? '9+' : '$_unreadNotifications',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              child: const Icon(Icons.notifications),
            ),
            onPressed: () {
              // Naviguer vers l'écran des notifications
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) => SizedBox(
                  height: MediaQuery.of(context).size.height * 0.9,
                  child: _notificationsScreen['screen'],
                ),
              );
              setState(() {
                _unreadNotifications = 0;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue,
                    Colors.blue.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Profil utilisateur en haut
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.3),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 45,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Jean Dupont',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'jean.dupont@exemple.com',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(_profileScreen['icon'], color: Colors.blue),
              title: const Text('Mon Profil'),
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: _profileScreen['screen'],
                  ),
                );
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              leading: Icon(Icons.settings_outlined, color: Colors.blue),
              title: const Text('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Naviguer vers paramètres
              },
            ),
            ListTile(
              leading: Icon(Icons.help_outline, color: Colors.blue),
              title: const Text('Aide et support'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Naviguer vers aide
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter la déconnexion
              },
            ),
          ],
        ),
      ),
      
      // Corps de l'application avec animation de fondu
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _screens[_selectedIndex]['screen'],
      ),
      
      // Barre de navigation inférieure avec seulement 3 éléments
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          height: 80,
          destinations: [
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _selectedIndex == 0 ? Colors.blue.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[0]['icon'],
                  color: _selectedIndex == 0 ? Colors.blue : Colors.grey.shade600,
                  size: 28,
                ),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[0]['activeIcon'],
                  color: Colors.blue,
                  size: 28,
                ),
              ),
              label: _screens[0]['title'],
            ),
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _selectedIndex == 1 ? Colors.blue.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[1]['icon'],
                  color: _selectedIndex == 1 ? Colors.blue : Colors.grey.shade600,
                  size: 28,
                ),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[1]['activeIcon'],
                  color: Colors.blue,
                  size: 28,
                ),
              ),
              label: _screens[1]['title'],
            ),
            NavigationDestination(
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _selectedIndex == 2 ? Colors.blue.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[2]['icon'],
                  color: _selectedIndex == 2 ? Colors.blue : Colors.grey.shade600,
                  size: 28,
                ),
              ),
              selectedIcon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _screens[2]['activeIcon'],
                  color: Colors.blue,
                  size: 28,
                ),
              ),
              label: _screens[2]['title'],
            ),
          ],
        ),
      ),
    );
  }
}
