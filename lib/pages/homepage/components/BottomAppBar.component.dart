import 'package:flutter/material.dart';

class BottomAppBarComponent extends StatefulWidget {

  const BottomAppBarComponent({ super.key });

  @override
  State<BottomAppBarComponent> createState() => BottomAppBarState();
}

class BottomAppBarState extends State<BottomAppBarComponent> {

  static int _selectedIndex = 0;

  static const List<BottomNavigationBarItem> _bottomBarOptions = <BottomNavigationBarItem>[
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search',),
    BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Playlists'),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          items: _bottomBarOptions,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped
        )
    );
  }

}