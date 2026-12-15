import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../actor_navigation.dart';
import '../theme/app_colors.dart';
import 'chat_badge.dart';

/// Customer bottom navigation. Every destination is a Customer
/// route; see [customerDestinations].
class CustomerNav extends StatelessWidget {
  const CustomerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go(customerDestinations[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined), label: 'Requests'),
          NavigationDestination(
              icon: ChatBadgeIcon(),
              selectedIcon: ChatBadgeIcon(
                  icon: Icons.chat_bubble, color: AppColors.primary),
              label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      );
}

/// Worker bottom navigation. Every destination is a Worker route;
/// Profile is the Worker profile and Chats is the Worker-mounted
/// inbox, so a Worker can never land on Customer Home/Profile
/// from here. See [workerDestinations].
class WorkerNav extends StatelessWidget {
  const WorkerNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go(workerDestinations[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined), label: 'Requests'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Jobs'),
          NavigationDestination(
              icon: ChatBadgeIcon(),
              selectedIcon: ChatBadgeIcon(
                  icon: Icons.chat_bubble, color: AppColors.primary),
              label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      );
}
