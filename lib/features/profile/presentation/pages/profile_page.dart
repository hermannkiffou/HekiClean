import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_mode_notifier.dart';
import '../../../../core/utils/whatsapp_support.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../checkout/domain/entities/payment_method.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../../checkout/presentation/widgets/address_form_sheet.dart';
import '../../../notifications/data/push_notification_service.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../notifications/presentation/providers/push_notification_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final addresses = ref.watch(addressesProvider);
    final methods = ref.watch(paymentMethodsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(appText(context, 'Profil', 'Profile'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.navy,
                child: Text(
                  user?.initial ?? 'H',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    color: AppColors.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            (user?.name.isNotEmpty ?? false)
                                ? user!.name
                                : appText(
                                    context,
                                    'Client Heki',
                                    'Heki customer',
                                  ),
                            style: text.titleLarge,
                          ),
                        ),
                        if (user?.isAdmin == true) ...[
                          const SizedBox(width: 8),
                          Tooltip(
                            message: appText(
                              context,
                              'Administration',
                              'Administration',
                            ),
                            child: Material(
                              color: Colors.red,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => context.push(AppRoutes.admin),
                                child: const SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: Center(
                                    child: Text(
                                      'A',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      (user?.phone.isNotEmpty ?? false)
                          ? user!.phone
                          : '+225 07 00 00 00 00',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          SectionTitle(
            title: appText(context, 'Adresses enregistrées', 'Saved addresses'),
          ),
          const SizedBox(height: 12),
          AsyncValueView(
            value: addresses,
            data: (items) => Column(
              children: [
                for (final address in items) ...[
                  HekiCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Row(
                      children: [
                        const IconBadge(
                          icon: Icons.location_on_outlined,
                          size: 42,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(address.label, style: text.titleSmall),
                              Text(address.details, style: text.bodySmall),
                            ],
                          ),
                        ),
                        if (address.isDefault)
                          Eyebrow(appText(context, 'Par défaut', 'Default')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          HekiButton(
            label: appText(context, 'Ajouter une adresse', 'Add an address'),
            icon: Icons.add_location_alt_outlined,
            variant: HekiButtonVariant.outline,
            onPressed: () => _showAddAddressSheet(context, ref),
          ),

          const SizedBox(height: 28),
          SectionTitle(
            title: appText(context, 'Moyens de paiement', 'Payment methods'),
          ),
          const SizedBox(height: 12),
          AsyncValueView(
            value: methods,
            data: (items) => Column(
              children: [
                for (final method in items) ...[
                  HekiCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    radius: 20,
                    child: Row(
                      children: [
                        Icon(
                          method.kind == PaymentKind.cash
                              ? Icons.payments_outlined
                              : Icons.smartphone_outlined,
                          color: scheme.onSurface,
                        ),
                        const SizedBox(width: 14),
                        Text(
                          localizedPaymentMethod(context, method.label),
                          style: text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),

          const SizedBox(height: 28),
          SectionTitle(title: appText(context, 'Préférences', 'Preferences')),
          const SizedBox(height: 12),
          HekiCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            radius: 20,
            child: SwitchListTile(
              value: themeMode == ThemeMode.dark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              activeTrackColor: AppColors.gold,
              activeThumbColor: AppColors.ink,
              title: Text(
                appText(context, 'Mode sombre', 'Dark mode'),
                style: text.titleSmall,
              ),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
          ),
          const SizedBox(height: 10),
          HekiCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            radius: 20,
            child: Row(
              children: [
                const Icon(Icons.language_outlined),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText(context, 'Langue', 'Language'),
                        style: text.titleSmall,
                      ),
                      Text(
                        appText(
                          context,
                          'Choisissez la langue de l’application',
                          'Choose the app language',
                        ),
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                DropdownButton<String>(
                  value: locale.languageCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'fr', child: Text('Français')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(localeProvider.notifier).setLanguage(value);
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          SectionTitle(
            title: appText(context, 'Notifications push', 'Push notifications'),
          ),
          const SizedBox(height: 12),
          const _PushStatusCard(),
          const SizedBox(height: 28),
          SectionTitle(title: appText(context, 'Autres', 'More')),
          const SizedBox(height: 12),
          _ActionTile(
            icon: Icons.notifications_outlined,
            label: appText(context, 'Notifications', 'Notifications'),
            badgeCount: ref.watch(unreadNotificationsCountProvider),
            onTap: () => context.push(AppRoutes.notifications),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.help_outline,
            label: appText(context, 'Aide & support', 'Help & support'),
            onTap: () => openSupportWhatsApp(context),
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.description_outlined,
            label: appText(
              context,
              'Conditions générales',
              'Terms and conditions',
            ),
            onTap: () {},
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.logout,
            label: appText(context, 'Se déconnecter', 'Sign out'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(
                    appText(
                      context,
                      'Confirmer la déconnexion',
                      'Confirm sign out',
                    ),
                  ),
                  content: Text(
                    appText(
                      context,
                      'Voulez-vous vraiment vous déconnecter ?',
                      'Are you sure you want to sign out?',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(appText(context, 'Annuler', 'Cancel')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(
                        appText(context, 'Se déconnecter', 'Sign out'),
                      ),
                    ),
                  ],
                ),
              );
              if (confirmed != true || !context.mounted) return;
              final loadingDialog = showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const _SigningOutDialog(),
              );
              try {
                await ref.read(authControllerProvider.notifier).signOut();
              } finally {
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true).pop();
                }
                await loadingDialog;
              }
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddAddressSheet(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => const AddressFormSheet(),
    );
  }
}

class _SigningOutDialog extends StatelessWidget {
  const _SigningOutDialog();

  @override
  Widget build(BuildContext context) => Dialog(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HekiLoader(size: 52),
          const SizedBox(height: 18),
          Text(
            appText(context, 'Déconnexion en cours…', 'Signing out…'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    ),
  );
}

class _PushStatusCard extends ConsumerWidget {
  const _PushStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authControllerProvider);
    final service = ref.read(pushNotificationServiceProvider);

    return ValueListenableBuilder<PushStatus>(
      valueListenable: PushNotificationService.status,
      builder: (context, status, _) {
        final showSettings =
            status.state == PushRegistrationState.permissionDenied;
        final showRetry =
            user != null &&
            (showSettings ||
                status.state == PushRegistrationState.error ||
                status.state == PushRegistrationState.firebaseUnavailable);

        return HekiCard(
          padding: const EdgeInsets.all(14),
          radius: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: _icon(status.state), size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_title(context, status), style: text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      _description(context, status),
                      style: text.bodySmall?.copyWith(
                        color: _color(status.state),
                      ),
                    ),
                    if (showSettings || showRetry) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (showSettings)
                            OutlinedButton(
                              onPressed: () => AppSettings.openAppSettings(
                                type: AppSettingsType.notification,
                              ),
                              child: Text(
                                appText(context, 'Réglages', 'Settings'),
                              ),
                            ),
                          if (showRetry)
                            FilledButton.tonal(
                              onPressed: service.retry,
                              child: Text(
                                appText(context, 'Réessayer', 'Retry'),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _icon(PushRegistrationState state) => switch (state) {
    PushRegistrationState.active => Icons.notifications_active_outlined,
    PushRegistrationState.permissionDenied => Icons.notifications_off_outlined,
    PushRegistrationState.error ||
    PushRegistrationState.firebaseUnavailable => Icons.error_outline,
    _ => Icons.notifications_none,
  };

  Color _color(PushRegistrationState state) => switch (state) {
    PushRegistrationState.active => AppColors.success,
    PushRegistrationState.permissionDenied ||
    PushRegistrationState.error => AppColors.danger,
    _ => AppColors.muted,
  };

  String _title(BuildContext context, PushStatus status) =>
      switch (status.state) {
        PushRegistrationState.active => appText(
          context,
          'Notifications activées',
          'Notifications enabled',
        ),
        PushRegistrationState.permissionDenied => appText(
          context,
          'Notifications refusées',
          'Notifications denied',
        ),
        PushRegistrationState.registering ||
        PushRegistrationState.initializing => appText(
          context,
          'Enregistrement…',
          'Registering…',
        ),
        PushRegistrationState.error => appText(
          context,
          'Enregistrement impossible',
          'Registration failed',
        ),
        PushRegistrationState.firebaseUnavailable => appText(
          context,
          'Push indisponibles',
          'Push unavailable',
        ),
        PushRegistrationState.idle => appText(context, 'En attente', 'Waiting'),
      };

  String _description(BuildContext context, PushStatus status) =>
      switch (status.state) {
        PushRegistrationState.active => appText(
          context,
          'Cet appareil reçoit les alertes, même application fermée.',
          'This device receives alerts even when the app is closed.',
        ),
        PushRegistrationState.permissionDenied => appText(
          context,
          'Autorisez les notifications Heki Clean dans les réglages Android.',
          'Allow Heki Clean notifications in Android settings.',
        ),
        PushRegistrationState.registering => appText(
          context,
          'Association de cet appareil à votre compte…',
          'Linking this device to your account…',
        ),
        PushRegistrationState.initializing => appText(
          context,
          'Connexion au service Google…',
          'Connecting to Google services…',
        ),
        PushRegistrationState.idle => appText(
          context,
          'Connectez-vous pour recevoir les alertes de vos commandes.',
          'Sign in to receive your order alerts.',
        ),
        PushRegistrationState.firebaseUnavailable => appText(
          context,
          'Google Play Services est requis sur ce téléphone.',
          'Google Play Services is required on this phone.',
        ),
        PushRegistrationState.error => _detail(status),
      };

  String _detail(PushStatus status) {
    final detail = status.detail;
    if (detail == null || detail.isEmpty) return 'Erreur inconnue';
    return detail.length <= 160 ? detail : '${detail.substring(0, 160)}…';
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return HekiCard(
      onTap: onTap,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          if (badgeCount > 0) ...[
            Container(
              constraints: const BoxConstraints(minWidth: 22),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
