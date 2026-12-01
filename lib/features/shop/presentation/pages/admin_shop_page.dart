import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../profile/presentation/pages/admin_common.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../utils/shop_status_ui.dart';

/// Volet administration de la boutique : catalogue et commandes à approuver.
class AdminShopPage extends ConsumerWidget {
  const AdminShopPage({super.key, this.focusOrderId});

  /// Commande à déplier directement (ouverture depuis une notification push).
  final String? focusOrderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(appText(context, 'Boutique', 'Shop')),
          actions: [
            const NotificationBell(),
            IconButton(
              tooltip: appText(context, 'Actualiser', 'Refresh'),
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                ref.invalidate(shopAdminProductsProvider);
                ref.invalidate(shopAdminOrdersProvider);
                ref.invalidate(shopAdminEventsProvider);
              },
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.inventory_2_outlined),
                text: appText(context, 'Produits', 'Products'),
              ),
              Tab(
                icon: const Icon(Icons.receipt_long_outlined),
                text: appText(
                  context,
                  'Commandes à approuver',
                  'Orders to approve',
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _ShopProductsTab(),
            _ShopOrdersTab(focusOrderId: focusOrderId),
          ],
        ),
      ),
    );
  }
}

// --- Catalogue -----------------------------------------------------------

class _ShopProductsTab extends ConsumerWidget {
  const _ShopProductsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(shopAdminProductsProvider);

    return AsyncValueView(
      value: products,
      data: (list) => Stack(
        children: [
          ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final product = list[index];
              return HekiCard(
                padding: const EdgeInsets.all(14),
                radius: 20,
                child: Row(
                  children: [
                    IconBadge(
                      icon: Icons.soap_outlined,
                      size: 44,
                      highlighted: product.active,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${product.category} · ${formatFcfa(product.price)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${appText(context, 'Stock', 'Stock')} : ${product.stock}'
                            '${product.active ? '' : ' · ${appText(context, 'inactif', 'inactive')}'}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: appText(context, 'Modifier', 'Edit'),
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          showShopProductSheet(context, ref, product),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            right: 20,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: () => showShopProductSheet(context, ref, null),
              icon: const Icon(Icons.add_rounded),
              label: Text(appText(context, 'Produit', 'Product')),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showShopProductSheet(
  BuildContext context,
  WidgetRef ref,
  ShopProduct? product,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _ShopProductFormSheet(product: product),
  );
}

class _ShopProductFormSheet extends ConsumerStatefulWidget {
  const _ShopProductFormSheet({this.product});

  final ShopProduct? product;

  @override
  ConsumerState<_ShopProductFormSheet> createState() =>
      _ShopProductFormSheetState();
}

class _ShopProductFormSheetState extends ConsumerState<_ShopProductFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.product?.name ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final TextEditingController _category = TextEditingController(
    text: widget.product?.category ?? '',
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.product?.imageUrl ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: '${widget.product?.price ?? 0}',
  );
  late final TextEditingController _stock = TextEditingController(
    text: '${widget.product?.stock ?? 0}',
  );
  late bool _active = widget.product?.active ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _category.dispose();
    _imageUrl.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = int.tryParse(_price.text.trim());
    final stock = int.tryParse(_stock.text.trim());
    if (_name.text.trim().isEmpty ||
        _category.text.trim().isEmpty ||
        price == null ||
        price < 0 ||
        stock == null ||
        stock < 0) {
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Renseignez le nom, la catégorie, un prix et un stock valides.',
          'Enter a valid name, category, price and stock.',
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(shopDataSourceProvider)
          .saveProduct(
            id: widget.product?.id,
            name: _name.text.trim(),
            description: _description.text.trim().isEmpty
                ? null
                : _description.text.trim(),
            category: _category.text.trim(),
            imageUrl: _imageUrl.text.trim().isEmpty
                ? null
                : _imageUrl.text.trim(),
            price: price,
            stock: stock,
            active: _active,
          );
      ref.invalidate(shopAdminProductsProvider);
      ref.invalidate(shopProductsProvider);
      if (mounted) Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppErrorDialog(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Le produit n’a pas pu être enregistré. Réessayez.',
          'The product could not be saved. Please try again.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product == null
                  ? appText(context, 'Nouveau produit', 'New product')
                  : appText(context, 'Modifier le produit', 'Edit product'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: appText(context, 'Nom', 'Name'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: appText(context, 'Description', 'Description'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _category,
              decoration: InputDecoration(
                labelText: appText(context, 'Catégorie', 'Category'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _imageUrl,
              decoration: InputDecoration(
                labelText: appText(
                  context,
                  'URL de l’image (facultatif)',
                  'Image URL (optional)',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: appText(
                        context,
                        'Prix (FCFA)',
                        'Price (FCFA)',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: appText(context, 'Stock', 'Stock'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              title: Text(appText(context, 'Produit actif', 'Active product')),
              onChanged: (value) => setState(() => _active = value),
            ),
            const SizedBox(height: 12),
            HekiButton(
              label: appText(context, 'Enregistrer', 'Save'),
              icon: Icons.save_outlined,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

// --- Commandes -----------------------------------------------------------

class _ShopOrdersTab extends ConsumerWidget {
  const _ShopOrdersTab({this.focusOrderId});

  final String? focusOrderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopAdminOrdersProvider);

    return AsyncValueView(
      value: orders,
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: appText(context, 'Aucune commande', 'No orders'),
            message: appText(
              context,
              'Les commandes de la boutique apparaîtront ici.',
              'Shop orders will appear here.',
            ),
          );
        }
        final sorted = [...list]
          ..sort((a, b) {
            int rank(ShopOrder order) => switch (order.status) {
              ShopOrderStatus.pendingApproval => 0,
              ShopOrderStatus.approved => 1,
              ShopOrderStatus.preparing => 2,
              ShopOrderStatus.ready => 3,
              ShopOrderStatus.outForDelivery => 4,
              ShopOrderStatus.delivered => 5,
              ShopOrderStatus.cancelled => 6,
            };
            final byRank = rank(a).compareTo(rank(b));
            return byRank != 0 ? byRank : b.createdAt.compareTo(a.createdAt);
          });
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(shopAdminOrdersProvider);
            await ref.read(shopAdminOrdersProvider.future);
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _ShopOrderCard(
              order: sorted[index],
              initiallyExpanded: sorted[index].id == focusOrderId,
            ),
          ),
        );
      },
    );
  }
}

class _ShopOrderCard extends ConsumerStatefulWidget {
  const _ShopOrderCard({required this.order, this.initiallyExpanded = false});

  final ShopOrder order;
  final bool initiallyExpanded;

  @override
  ConsumerState<_ShopOrderCard> createState() => _ShopOrderCardState();
}

class _ShopOrderCardState extends ConsumerState<_ShopOrderCard> {
  late bool _expanded = widget.initiallyExpanded;

  Future<void> _changeStatus(ShopOrderStatus status) async {
    try {
      await ref
          .read(shopDataSourceProvider)
          .changeStatus(widget.order.id, status);
      ref.invalidate(shopAdminOrdersProvider);
      ref.invalidate(shopAdminEventsProvider);
      ref.invalidate(shopProductsProvider);
      ref.invalidate(shopAdminProductsProvider);
      ref.invalidate(shopOrdersProvider);
    } on AppException catch (error) {
      if (!mounted) return;
      await showAppErrorDialog(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Le statut n’a pas pu être modifié. Réessayez.',
          'The status could not be updated. Please try again.',
        ),
      );
    }
  }

  Future<void> _recordPayment() async {
    final input = await showDialog<AdminPaymentInput>(
      context: context,
      builder: (_) =>
          RecordAdminPaymentDialog(balanceDue: widget.order.remainingBalance),
    );
    if (input == null) return;
    try {
      await ref
          .read(shopDataSourceProvider)
          .pay(widget.order.id, input.amount, input.method, admin: true);
      ref.invalidate(shopAdminOrdersProvider);
      ref.invalidate(shopAdminEventsProvider);
      ref.invalidate(shopOrdersProvider);
    } on AppException catch (error) {
      if (!mounted) return;
      await showAppErrorDialog(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Le paiement n’a pas pu être enregistré. Réessayez.',
          'The payment could not be recorded. Please try again.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final english = Localizations.localeOf(context).languageCode == 'en';
    final text = Theme.of(context).textTheme;
    final status = order.status;
    final next = status.next;
    final canDeliver = next == ShopOrderStatus.delivered && order.isFullyPaid;

    return HekiCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: [
                IconBadge(icon: shopStatusIcon(status), size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${formatShortId(order.id)} · '
                        '${order.customerName ?? appText(context, 'Client', 'Customer')}',
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${shopStatusLabel(status, english: english)} · '
                        '${formatFcfa(order.total)}',
                        style: text.bodySmall,
                      ),
                      if (!order.isFullyPaid)
                        Text(
                          '${appText(context, 'Reste dû', 'Balance due')} : '
                          '${formatFcfa(order.remainingBalance)}',
                          style: text.labelSmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Text(appText(context, 'Articles', 'Items'), style: text.titleSmall),
            const SizedBox(height: 6),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.name} × ${line.quantity}',
                        style: text.bodyMedium,
                      ),
                    ),
                    Text(formatFcfa(line.total), style: text.bodyMedium),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            _Detail(
              icon: Icons.location_on_outlined,
              text: '${order.addressLabel} : ${order.addressDetails}',
            ),
            _Detail(
              icon: Icons.account_balance_wallet_outlined,
              text:
                  '${appText(context, 'Payé', 'Paid')} : ${formatFcfa(order.paidAmount)} / ${formatFcfa(order.total)}',
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (status == ShopOrderStatus.pendingApproval)
                  _ActionChip(
                    icon: Icons.check_circle_outline,
                    label: appText(context, 'Approuver', 'Approve'),
                    onTap: () => _changeStatus(ShopOrderStatus.approved),
                  ),
                if (next != null && status != ShopOrderStatus.pendingApproval)
                  _ActionChip(
                    icon: next == ShopOrderStatus.delivered
                        ? Icons.delivery_dining_outlined
                        : Icons.arrow_forward_rounded,
                    label: next == ShopOrderStatus.delivered
                        ? appText(context, 'Livrer', 'Deliver')
                        : shopStatusLabel(next, english: english),
                    onTap: canDeliver ? () => _changeStatus(next) : null,
                  ),
                if (status != ShopOrderStatus.delivered &&
                    status != ShopOrderStatus.cancelled &&
                    !order.isFullyPaid)
                  _ActionChip(
                    icon: Icons.payments_outlined,
                    label: appText(
                      context,
                      'Enregistrer un paiement',
                      'Record payment',
                    ),
                    onTap: _recordPayment,
                  ),
                if (status == ShopOrderStatus.pendingApproval ||
                    status == ShopOrderStatus.approved)
                  _ActionChip(
                    icon: Icons.cancel_outlined,
                    label: appText(context, 'Annuler', 'Cancel'),
                    onTap: () => _changeStatus(ShopOrderStatus.cancelled),
                  ),
              ],
            ),
            if (next == ShopOrderStatus.delivered && !order.isFullyPaid) ...[
              const SizedBox(height: 10),
              Text(
                appText(
                  context,
                  'Livraison bloquée : la commande doit être totalement payée.',
                  'Delivery blocked: the order must be fully paid.',
                ),
                style: text.bodySmall?.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              appText(context, 'Historique', 'History'),
              style: text.titleSmall,
            ),
            const SizedBox(height: 8),
            _ShopHistory(orderId: order.id),
          ],
        ],
      ),
    );
  }
}

class _ShopHistory extends ConsumerWidget {
  const _ShopHistory({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(shopAdminHistoryProvider(orderId));
    return AsyncValueView(
      value: history,
      data: (events) {
        if (events.isEmpty) {
          return Text(
            appText(context, 'Aucun événement.', 'No events yet.'),
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        final locale = Localizations.localeOf(context).languageCode;
        return Column(
          children: [
            for (final event in events.reversed) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    event.isPayment ? Icons.payments_outlined : Icons.circle,
                    size: event.isPayment ? 18 : 10,
                    color: event.isPayment
                        ? AppColors.success
                        : Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.note ??
                              shopStatusLabel(
                                ShopOrderStatus.fromBackend(event.status),
                                english: locale == 'en',
                              ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${formatShortDate(event.occurredAt, languageCode: locale)} · '
                          '${formatTime(event.occurredAt)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
