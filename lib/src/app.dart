import 'package:flutter/material.dart';
import 'theme.dart';
import 'features/library/library_screen.dart';

class DavimagApp extends StatelessWidget {
  const DavimagApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DAVIMAG',
      debugShowCheckedModeBanner: false,
      theme: DavimagTheme.build(),
      home: const LibraryScreen(),
    );
  }
}
