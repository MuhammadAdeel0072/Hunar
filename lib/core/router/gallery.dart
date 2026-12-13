import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/screen_catalogue.dart';
import '../theme/app_colors.dart';

/// Lists all 176 screens so you can open and review each one on the phone.
/// Only compiled in with --dart-define=SHOW_GALLERY=true (v5.1.2).
class ScreenGallery extends StatefulWidget {
  const ScreenGallery({super.key});
  @override
  State<ScreenGallery> createState() => _GalleryState();
}

class _GalleryState extends State<ScreenGallery> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final ids = screenCatalogue.keys
        .where((id) => '${screenCatalogue[id]} $id'
            .toLowerCase()
            .contains(_q.toLowerCase()))
        .toList()
      ..sort();
    return Scaffold(
      appBar: AppBar(
          title: Text('All screens (${screenCatalogue.length})',
              style: const TextStyle(fontWeight: FontWeight.w700))),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: const InputDecoration(
                    hintText: 'Search screen name or number',
                    prefixIcon: Icon(Icons.search)))),
        Expanded(
          child: ListView.separated(
            itemCount: ids.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => ListTile(
              leading: CircleAvatar(
                  backgroundColor: AppColors.tint,
                  child: Text('${ids[i]}',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryPressed))),
              title: Text(screenCatalogue[ids[i]]!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/screen/${ids[i]}'),
            ),
          ),
        ),
      ]),
    );
  }
}
