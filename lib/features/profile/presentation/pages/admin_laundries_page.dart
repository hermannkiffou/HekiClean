import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/admin_laundry.dart';
import '../providers/admin_providers.dart';
import 'admin_common.dart';

class AdminLaundriesPage extends StatelessWidget {
  const AdminLaundriesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(appText(context, 'Blanchisseries', 'Laundry partners')),
    ),
    body: const AdminLaundriesView(),
  );
}

class AdminLaundriesView extends ConsumerWidget {
  const AdminLaundriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: HekiButton(
          label: appText(
            context,
            'Enregistrer une blanchisserie',
            'Add a laundry partner',
          ),
          icon: Icons.add,
          onPressed: () => _editLaundry(context, ref),
        ),
      ),
      Expanded(
        child: AsyncValueView(
          value: ref.watch(adminLaundriesProvider),
          data: (laundries) => laundries.isEmpty
              ? EmptyState(
                  icon: Icons.local_laundry_service_outlined,
                  title: appText(
                    context,
                    'Aucune blanchisserie',
                    'No laundry partners yet',
                  ),
                  message: appText(
                    context,
                    'Enregistrez vos partenaires pour leur attribuer des commandes.',
                    'Add laundry partners so you can assign orders to them.',
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => ref.refresh(adminLaundriesProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: laundries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _LaundryCard(
                      laundry: laundries[index],
                      onEdit: () =>
                          _editLaundry(context, ref, laundries[index]),
                    ),
                  ),
                ),
        ),
      ),
    ],
  );
}

class _LaundryCard extends StatelessWidget {
  const _LaundryCard({required this.laundry, required this.onEdit});
  final AdminLaundry laundry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => HekiCard(
    child: Row(
      children: [
        const IconBadge(icon: Icons.local_laundry_service_outlined, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(laundry.name, style: Theme.of(context).textTheme.titleSmall),
              Text(laundry.phone, style: Theme.of(context).textTheme.bodySmall),
              Text(
                laundry.address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                laundry.active
                    ? appText(context, 'Active', 'Active')
                    : appText(context, 'Désactivée', 'Inactive'),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onEdit,
          tooltip: appText(context, 'Modifier', 'Edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
  );
}

Future<void> _editLaundry(
  BuildContext context,
  WidgetRef ref, [
  AdminLaundry? laundry,
]) async {
  final input = await showDialog<_LaundryInput>(
    context: context,
    builder: (_) => _LaundryDialog(laundry: laundry),
  );
  if (input == null || !context.mounted) return;
  try {
    await ref.read(saveAdminLaundryProvider)(
      id: laundry?.id,
      name: input.name,
      contactName: input.contactName,
      phone: input.phone,
      address: input.address,
      notes: input.notes,
      active: input.active,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (context.mounted) ref.invalidate(adminLaundriesProvider);
  } on AppException catch (error) {
    if (context.mounted) {
      await showAdminMessage(
        context,
        appText(
          context,
          'Blanchisserie non enregistrée',
          'Laundry partner not saved',
        ),
        error.message,
      );
    }
  }
}

class _LaundryInput {
  const _LaundryInput(
    this.name,
    this.contactName,
    this.phone,
    this.address,
    this.notes,
    this.active,
  );
  final String name;
  final String? contactName;
  final String phone;
  final String address;
  final String? notes;
  final bool active;
}

class _LaundryDialog extends StatefulWidget {
  const _LaundryDialog({this.laundry});
  final AdminLaundry? laundry;

  @override
  State<_LaundryDialog> createState() => _LaundryDialogState();
}

class _LaundryDialogState extends State<_LaundryDialog> {
  late final _name = TextEditingController(text: widget.laundry?.name);
  late final _contact = TextEditingController(
    text: widget.laundry?.contactName,
  );
  late final _phone = TextEditingController(text: widget.laundry?.phone);
  late final _address = TextEditingController(text: widget.laundry?.address);
  late final _notes = TextEditingController(text: widget.laundry?.notes);
  bool _active = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _active = widget.laundry?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _address.text.trim().isEmpty) {
      setState(
        () => _error = appText(
          context,
          'Nom, téléphone et adresse sont obligatoires.',
          'Name, phone and address are required.',
        ),
      );
      return;
    }
    Navigator.of(context).pop(
      _LaundryInput(
        _name.text.trim(),
        _contact.text.trim(),
        _phone.text.trim(),
        _address.text.trim(),
        _notes.text.trim(),
        _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      appText(
        context,
        widget.laundry == null
            ? 'Nouvelle blanchisserie'
            : 'Modifier la blanchisserie',
        widget.laundry == null ? 'Add laundry partner' : 'Edit laundry partner',
      ),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: appText(context, 'Nom', 'Name'),
            ),
          ),
          TextField(
            controller: _contact,
            decoration: InputDecoration(
              labelText: appText(context, 'Contact', 'Contact'),
            ),
          ),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: appText(context, 'Téléphone', 'Phone'),
            ),
          ),
          TextField(
            controller: _address,
            decoration: InputDecoration(
              labelText: appText(context, 'Adresse', 'Address'),
            ),
          ),
          TextField(
            controller: _notes,
            decoration: InputDecoration(
              labelText: appText(context, 'Notes', 'Notes'),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _active,
            onChanged: (value) => setState(() => _active = value),
            title: Text(appText(context, 'Active', 'Active')),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(appText(context, 'Annuler', 'Cancel')),
      ),
      FilledButton(
        onPressed: _save,
        child: Text(appText(context, 'Enregistrer', 'Save')),
      ),
    ],
  );
}
