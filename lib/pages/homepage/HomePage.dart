import 'package:flutter/material.dart';
import 'package:lotus/pages/homepage/components/BottomAppBar.component.dart';
import 'package:lotus/pages/homepage/components/LatestPlaylist.component.dart';

class HomePage extends StatelessWidget {

  const HomePage({ super.key });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatestPlaylistComponent(),
      bottomNavigationBar: BottomAppBarComponent(),
    );
  }
}