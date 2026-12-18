import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() => runApp(const ProviderScope(child: TaxMateApp()));

class TaxMateApp extends StatelessWidget {
  const TaxMateApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'TaxMate AU',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0E5A6B), useMaterial3: true),
        darkTheme: ThemeData(
            colorSchemeSeed: const Color(0xFF0E5A6B), brightness: Brightness.dark, useMaterial3: true),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  static const _tabs = <(String, IconData)>[
    ('Home', Icons.home_outlined),
    ('Documents', Icons.folder_open),
    ('Records', Icons.receipt_long),
    ('Learn', Icons.menu_book_outlined),
    ('Reports', Icons.auto_awesome),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_tabs[_i].$1)),
        body: Center(child: Text('${_tabs[_i].$1} — TODO (see docs/ROADMAP.md)')),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (v) => setState(() => _i = v),
          destinations: [for (final t in _tabs) NavigationDestination(icon: Icon(t.$2), label: t.$1)],
        ),
      );
}
