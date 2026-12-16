import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/data/journey_logic.dart' show statusLabel;
import '../../core/data/support_logic.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';

/// Phase 9: customers/professionals submit and track support tickets.
class SupportTicketsScreen extends StatefulWidget {
  const SupportTicketsScreen({super.key});
  @override
  State<SupportTicketsScreen> createState() => _State();
}

class _State extends State<SupportTicketsScreen> {
  String _category = 'other';
  String _priority = 'normal';
  final _subject = TextEditingController();
  final _description = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    final error = validateTicket(category: _category, subject: _subject.text, description: _description.text, priority: _priority);
    if (user == null || error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Please sign in.')));
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseFirestore.instance.collection('supportTickets').add({
        'userId': user.uid,
        'category': _category,
        'subject': _subject.text.trim(),
        'description': _description.text.trim(),
        'message': _description.text.trim(),
        'priority': _priority,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _subject.clear();
      _description.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support ticket submitted.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not submit ticket. Please try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Support tickets')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [for (final c in supportCategories) DropdownMenuItem(value: c, child: Text(statusLabel(c)))],
          onChanged: (v) => setState(() => _category = v ?? 'other'),
        ),
        const SizedBox(height: AppSpace.md),
        DropdownButtonFormField<String>(
          value: _priority,
          decoration: const InputDecoration(labelText: 'Priority'),
          items: [for (final p in supportPriorities) DropdownMenuItem(value: p, child: Text(statusLabel(p)))],
          onChanged: (v) => setState(() => _priority = v ?? 'normal'),
        ),
        const SizedBox(height: AppSpace.md),
        TextField(controller: _subject, decoration: const InputDecoration(labelText: 'Subject')),
        const SizedBox(height: AppSpace.md),
        TextField(controller: _description, maxLines: 4, decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true)),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : _submit, child: const Text('Submit ticket')),
        const SizedBox(height: 24),
        const SectionHeader(title: 'My tickets'),
        if (uid == null)
          const Text('Sign in to see your tickets.')
        else
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('supportTickets').where('userId', isEqualTo: uid).limit(50).snapshots(),
            builder: (context, snap) {
              if (snap.hasError) return const Text('Could not load tickets.');
              if (!snap.hasData) return const SkeletonList(count: 2, padding: EdgeInsets.zero);
              if (snap.data!.docs.isEmpty) return const Text('No support tickets yet.');
              return Column(children: [
                for (final d in snap.data!.docs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: Card(
                      child: ListTile(
                        title: Text('${d.data()['subject'] ?? 'Ticket'}',
                            style: AppType.bodyStrong),
                        subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpace.sm),
                              StatusBadge(
                                  label: statusLabel(d.data()['status'] ?? 'open'),
                                  tone: statusTone(d.data()['status'] ?? 'open')),
                              const SizedBox(height: AppSpace.xs),
                              Text('${statusLabel(d.data()['priority'] ?? 'normal')} priority'),
                              if ('${d.data()['reply'] ?? ''}'.isNotEmpty)
                                Text('Reply: ${d.data()['reply']}'),
                            ]),
                      ),
                    ),
                  ),
              ]);
            },
          ),
      ]),
    );
  }
}
