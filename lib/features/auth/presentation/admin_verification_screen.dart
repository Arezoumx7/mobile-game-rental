import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/mock_data_service.dart';

class AdminVerificationScreen extends ConsumerStatefulWidget {
  const AdminVerificationScreen({super.key});

  @override
  ConsumerState<AdminVerificationScreen> createState() =>
      _AdminVerificationScreenState();
}

class _AdminVerificationScreenState
    extends ConsumerState<AdminVerificationScreen> {
  final Set<String> _verifiedOwners = {'owner-1'};

  @override
  Widget build(BuildContext context) {
    final owners = ref
        .watch(mockUsersProvider)
        .where((u) => u.role == UserRole.owner)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Owner & Moderasi')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: owners.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final owner = owners[index];
          final isVerified = _verifiedOwners.contains(owner.id);

          return Card(
            child: ListTile(
              leading: Icon(
                isVerified ? Icons.verified : Icons.pending_actions,
                color: isVerified ? Colors.green : Colors.orange,
              ),
              title: Text(owner.storeName ?? owner.name),
              subtitle: Text('${owner.name} • ${owner.address ?? "-"}'),
              trailing: FilledButton(
                onPressed: () {
                  setState(() {
                    if (isVerified) {
                      _verifiedOwners.remove(owner.id);
                    } else {
                      _verifiedOwners.add(owner.id);
                    }
                  });
                },
                child: Text(isVerified ? 'Terverifikasi' : 'Verifikasi'),
              ),
            ),
          );
        },
      ),
    );
  }
}
