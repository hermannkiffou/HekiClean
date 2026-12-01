import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/admin_customer.dart';
import '../providers/admin_providers.dart';

class AdminCustomersPage extends ConsumerWidget {
  const AdminCustomersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(appText(context, 'Clients', 'Customers'))),
    body: AsyncValueView(
      value: ref.watch(adminCustomersProvider),
      data: (customers) => customers.isEmpty
          ? EmptyState(
              icon: Icons.people_outline,
              title: appText(context, 'Aucun client', 'No customers yet'),
              message: appText(
                context,
                'Les comptes clients apparaîtront ici.',
                'Customer accounts will appear here.',
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(adminCustomersProvider.future),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: customers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _CustomerCard(customer: customers[index]),
              ),
            ),
    ),
  );
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer});
  final AdminCustomer customer;

  @override
  Widget build(BuildContext context) => HekiCard(
    child: Row(
      children: [
        const IconBadge(icon: Icons.person_outline, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                customer.phone,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
