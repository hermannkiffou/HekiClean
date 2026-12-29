import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/checkout_providers.dart';

class AddressFormSheet extends ConsumerStatefulWidget {
  const AddressFormSheet({super.key});

  @override
  ConsumerState<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<AddressFormSheet> {
  final _labelController = TextEditingController();
  final _detailsController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _labelController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(addAddressProvider)(
        label: _labelController.text,
        details: _detailsController.text,
      );
      ref.invalidate(addressesProvider);
      if (mounted) Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppErrorDialog(
        context,
        title: appText(context, 'Adresse non enregistrée', 'Address not saved'),
        message: error.message,
      );
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText(context, 'Nouvelle adresse', 'New address'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _labelController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: appText(
                context,
                'Nom (ex. Domicile, Bureau)',
                'Label (e.g. Home, Work)',
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _detailsController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: appText(context, 'Adresse complète', 'Full address'),
            ),
          ),
          const SizedBox(height: 20),
          HekiButton(
            label: appText(context, 'Enregistrer', 'Save'),
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
