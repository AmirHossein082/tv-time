import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/guest_gate.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  int _indexForLocation(String location) {
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/watchlist')) return 2;
    if (location.startsWith('/profile') || location.startsWith('/auth')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexForLocation(location);
    final isGuest = ref.watch(isGuestProvider);

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          context.go('/home');
        }
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex.clamp(0, 3),
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          iconSize: 22,
          selectedLabelStyle: const TextStyle(height: 1.2),
          unselectedLabelStyle: const TextStyle(height: 1.2),
          onTap: (index) {
            switch (index) {
              case 0:
                context.go('/home');
              case 1:
                context.go('/search');
              case 2:
                context.go('/watchlist');
              case 3:
                if (isGuest) {
                  context.push('/auth/login');
                } else {
                  context.go('/profile');
                }
            }
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'خانه',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'جستجو',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.playlist_play),
              label: 'فهرست',
            ),
            BottomNavigationBarItem(
              icon: Icon(isGuest ? Icons.login : Icons.person_outline),
              activeIcon: Icon(isGuest ? Icons.login : Icons.person),
              label: isGuest ? 'ورود' : 'پروفایل',
            ),
          ],
        ),
      ),
    );
  }
}
