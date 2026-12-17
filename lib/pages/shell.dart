import 'dart:ui';
import 'package:flutter/material.dart';
import 'discover.dart';
import 'mine.dart';
import 'library.dart';
import 'settings.dart';
import 'search.dart';

class RexShell extends StatefulWidget {
  const RexShell({super.key});
  @override
  State<RexShell> createState() => _RexShellState();
}

class _RexShellState extends State<RexShell> {
  int _index = 0;
  static const _tabs = [
    (Icons.explore, '发现'),
    (Icons.account_circle, '我的'),
    (Icons.inventory_2, '资源库'),
    (Icons.settings, '设置'),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = _index == 0;
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: const [
              DiscoverPage(),
              MinePage(),
              LibraryPage(),
              SettingsPage(),
            ],
          ),
          Positioned(
            left: 16, right: 16, bottom: 22,
            child: Row(
              children: [
                Expanded(child: _capsuleNav(dark)),
                const SizedBox(width: 12),
                _searchButton(dark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _capsuleNav(bool dark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF17141F).withOpacity(0.72)
                : Colors.white.withOpacity(0.82),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
                color: dark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.05)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.16),
                  blurRadius: 24, offset: const Offset(0, 8)),
            ],
          ),
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final selected = i == _index;
              final fg = dark ? Colors.white : Colors.black;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _index = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    decoration: BoxDecoration(
                      color: selected
                          ? (dark ? Colors.white.withOpacity(0.18) : Colors.black.withOpacity(0.09))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(29),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_tabs[i].$1,
                            size: 26,
                            color: selected ? fg : fg.withOpacity(0.62)),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_tabs[i].$2,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                    color: selected ? fg : fg.withOpacity(0.62))),
                            if (selected)
                              Icon(Icons.unfold_more, size: 12, color: fg.withOpacity(0.7)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _searchButton(bool dark) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Material(
          color: dark
              ? const Color(0xFF17141F).withOpacity(0.72)
              : Colors.white.withOpacity(0.82),
          child: InkWell(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SearchPage())),
            child: SizedBox(
              width: 72, height: 72,
              child: Icon(Icons.search,
                  size: 30, color: dark ? Colors.white : Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}
