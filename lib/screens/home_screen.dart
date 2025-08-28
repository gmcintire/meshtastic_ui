import 'package:flutter/material.dart';
import 'messages_screen.dart';
import 'nodes_screen.dart';
import 'map_screen.dart';
import 'waypoints_screen.dart';
import 'devices_screen.dart';
import 'telemetry_screen.dart';
import 'channel_config_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 5; // Start on Devices screen (index 5)
  
  final List<Widget> _screens = [
    const MessagesScreen(),
    const NodesScreen(),
    const MapScreen(),
    const WaypointsScreen(),
    const TelemetryScreen(),
    const DevicesScreen(),
    const ChannelConfigScreen(),
    const SettingsScreen(),
  ];
  
  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.message_outlined),
      selectedIcon: Icon(Icons.message),
      label: 'Messages',
    ),
    NavigationDestination(
      icon: Icon(Icons.device_hub_outlined),
      selectedIcon: Icon(Icons.device_hub),
      label: 'Nodes',
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: 'Map',
    ),
    NavigationDestination(
      icon: Icon(Icons.place_outlined),
      selectedIcon: Icon(Icons.place),
      label: 'Waypoints',
    ),
    NavigationDestination(
      icon: Icon(Icons.analytics_outlined),
      selectedIcon: Icon(Icons.analytics),
      label: 'Telemetry',
    ),
    NavigationDestination(
      icon: Icon(Icons.bluetooth_outlined),
      selectedIcon: Icon(Icons.bluetooth),
      label: 'Devices',
    ),
    NavigationDestination(
      icon: Icon(Icons.tune_outlined),
      selectedIcon: Icon(Icons.tune),
      label: 'Channels',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: _destinations.map((dest) => NavigationRailDestination(
              icon: dest.icon,
              selectedIcon: dest.selectedIcon,
              label: Text(dest.label),
            )).toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }
}