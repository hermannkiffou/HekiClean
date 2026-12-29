import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/address.dart';
import '../widgets/address_form_sheet.dart';
import '../providers/checkout_providers.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  late DateTime _pickupDate;
  late String _pickupSlot;
  late DateTime _deliveryDate;
  late String _deliverySlot;
  String? _addressId;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(checkoutProvider);
    _pickupDate = draft.pickupDate;
    _pickupSlot = draft.pickupSlot;
    _deliveryDate = draft.deliveryDate;
    _deliverySlot = draft.deliverySlot;
    _addressId = draft.address?.id;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickPickupDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked == null) return;
    setState(() {
      _pickupDate = picked;
      if (!_dateOnly(_deliveryDate).isAfter(_dateOnly(picked))) {
        _deliveryDate = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _pickDeliveryDate() async {
    final first = _pickupDate.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate.isBefore(first) ? first : _deliveryDate,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 45)),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final addresses = ref.watch(addressesProvider);
    final slots = ref.watch(timeSlotsProvider).value ?? const [];
    final slotLabels = [for (final s in slots) s.label];

    Address? selected;
    final list = addresses.value;
    if (list != null && list.isNotEmpty) {
      selected =
          list.where((a) => a.id == _addressId).firstOrNull ??
          list.where((a) => a.isDefault).firstOrNull ??
          list.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText(context, 'Ramassage & livraison', 'Pickup & delivery'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Block(
            icon: Icons.location_on_outlined,
            title: appText(context, 'Adresse de ramassage', 'Pickup address'),
            child: AsyncValueView(
              value: addresses,
              data: (items) => Column(
                children: [
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        appText(
                          context,
                          'Ajoutez une adresse pour organiser le ramassage.',
                          'Add an address to schedule pickup.',
                        ),
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final address in items) ...[
                    _AddressTile(
                      address: address,
                      selected: address.id == selected?.id,
                      onTap: () => setState(() => _addressId = address.id),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: _showAddAddressSheet,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: Text(
                      appText(context, 'Ajouter une adresse', 'Add an address'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Block(
            icon: Icons.local_shipping_outlined,
            title: appText(context, 'Ramassage à domicile', 'Home pickup'),
            child: _SlotPicker(
              dateLabel: formatLongDate(
                _pickupDate,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
              onDateTap: _pickPickupDate,
              slots: slotLabels,
              selected: _pickupSlot,
              onSelect: (s) => setState(() => _pickupSlot = s),
            ),
          ),
          const SizedBox(height: 16),
          _Block(
            icon: Icons.delivery_dining_outlined,
            title: appText(
              context,
              'Livraison après lavage',
              'Delivery after cleaning',
            ),
            child: _SlotPicker(
              dateLabel: formatLongDate(
                _deliveryDate,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
              onDateTap: _pickDeliveryDate,
              slots: slotLabels,
              selected: _deliverySlot,
              onSelect: (s) => setState(() => _deliverySlot = s),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.ink, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    appText(
                      context,
                      'Notre coursier vous prévient 15 minutes avant son arrivée, à l\'aller comme au retour.',
                      'Our courier will notify you 15 minutes before arrival for pickup and delivery.',
                    ),
                    style: text.bodySmall?.copyWith(color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: HekiButton(
            label: appText(
              context,
              'Continuer vers le paiement',
              'Continue to payment',
            ),
            icon: Icons.arrow_forward,
            onPressed: selected == null
                ? null
                : () {
                    ref
                        .read(checkoutProvider.notifier)
                        .setSchedule(
                          address: selected!,
                          pickupDate: _pickupDate,
                          pickupSlot: _pickupSlot,
                          deliveryDate: _deliveryDate,
                          deliverySlot: _deliverySlot,
                        );
                    context.push(AppRoutes.payment);
                  },
          ),
        ),
      ),
    );
  }

  Future<void> _showAddAddressSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const AddressFormSheet(),
  );
}

class _Block extends StatelessWidget {
  const _Block({required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HekiCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: icon, size: 38),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: text.titleMedium)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final Address address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return HekiCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: scheme.surfaceContainerHighest,
      borderColor: selected ? AppColors.gold : Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(address.label, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(address.details, style: text.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.circle_outlined,
            color: selected ? AppColors.gold : scheme.outline,
          ),
        ],
      ),
    );
  }
}

class _SlotPicker extends StatelessWidget {
  const _SlotPicker({
    required this.dateLabel,
    required this.onDateTap,
    required this.slots,
    required this.selected,
    required this.onSelect,
  });

  final String dateLabel;
  final VoidCallback onDateTap;
  final List<String> slots;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onDateTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 18),
                const SizedBox(width: 12),
                Expanded(child: Text(dateLabel, style: text.bodyMedium)),
                const Icon(Icons.edit_outlined, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in slots)
              HekiPill(
                label: slot,
                selected: slot == selected,
                onTap: () => onSelect(slot),
              ),
          ],
        ),
      ],
    );
  }
}
