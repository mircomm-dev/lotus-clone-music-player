import 'package:flutter/material.dart';
import 'package:lotus/presentation/pages/music-player/music-player.screen.dart';
import 'package:lotus/presentation/pages/settings-page/settings-page.dart';
import 'package:lotus/presentation/pages/homepage/homepage.dart';
import 'package:lotus/presentation/pages/playlist-page/playlist-page.dart';
import 'package:lotus/presentation/pages/search-page/search-page.dart';
import 'package:lotus/presentation/theme/lotus-icons.dart';

class MainScreen extends StatefulWidget {

  const MainScreen({ super.key });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>{
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    SearchPage(),
    const PlaylistPage(),
    MusicPlayerScreen()
    // const SettingsPage()
  ];

  static final List<BottomNavigationBarItem> _bottomBarOptions = <BottomNavigationBarItem>[
    BottomNavigationBarItem(icon: LotusIcons.home, label: 'Home'),
    BottomNavigationBarItem(icon: LotusIcons.search, label: 'Search',),
    BottomNavigationBarItem(icon: LotusIcons.list, label: 'Playlists'),
    BottomNavigationBarItem(icon: Icon(Icons.music_note), label: 'Player'),
    // BottomNavigationBarItem(icon: LotusIcons.settings, label: 'Settings'),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
          items: _bottomBarOptions,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped
      )
    );
  }
}