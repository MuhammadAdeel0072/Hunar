import 'package:flutter/material.dart';

import '../features/profile/profile_screens.dart';

class Scr037WorkerProfile extends StatelessWidget {
  const Scr037WorkerProfile({super.key});

  @override
  Widget build(BuildContext context) =>
      const ProfileOverviewScreen(workerOnly: true);
}
