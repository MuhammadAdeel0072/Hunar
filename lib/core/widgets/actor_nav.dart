import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../actor_navigation.dart';
import '../theme/app_colors.dart';
import 'chat_badge.dart';
import 'ui_kit.dart';

/// Customer bottom navigation. Every destination is a Customer
/// route; see [customerDestinations].
class CustomerNav extends StatelessWidget {
  const CustomerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavLabelScale(
          child: NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go(customerDestinations[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.search),
              selectedIcon: Icon(Icons.search, color: AppColors.primary),
              label: 'Search'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox, color: AppColors.primary),
              label: 'Requests'),
          NavigationDestination(
              icon: ChatBadgeIcon(),
              selectedIcon: ChatBadgeIcon(
                  icon: Icons.chat_bubble, color: AppColors.primary),
              label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Profile'),
        ],
      ));
}

/// Worker bottom navigation. Every destination is a Worker route;
/// Profile is the Worker profile and Chats is the Worker-mounted
/// inbox, so a Worker can never land on Customer Home/Profile
/// from here. See [workerDestinations].
class WorkerNav extends StatelessWidget {
  const WorkerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavLabelScale(
          child: NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go(workerDestinations[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox, color: AppColors.primary),
              label: 'Requests'),
          NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work, color: AppColors.primary),
              label: 'Jobs'),
          NavigationDestination(
              icon: ChatBadgeIcon(),
              selectedIcon: ChatBadgeIcon(
                  icon: Icons.chat_bubble, color: AppColors.primary),
              label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Profile'),
        ],
      ));
}
