import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Session administrateur en mémoire.
///
/// Le mot de passe n'est demandé qu'une fois par visite du volet : toutes les
/// pages d'administration ouvertes restent accessibles, puis l'accès se
/// reverrouille dès qu'il ne reste plus aucune page admin à l'écran.
class AdminAccess extends Notifier<bool> {
  int _gates = 0;
  Timer? _lockTimer;

  /// Vrai lorsqu'une demande de mot de passe est déjà affichée.
  bool promptOpen = false;

  @override
  bool build() {
    ref.onDispose(() => _lockTimer?.cancel());
    return false;
  }

  void attach() {
    _gates++;
    _lockTimer?.cancel();
    _lockTimer = null;
  }

  void detach() {
    if (_gates > 0) _gates--;
    if (_gates > 0) return;
    // Laisse la navigation monter la page suivante avant de refermer : sinon
    // un simple retour à l'accueil admin redemanderait le mot de passe.
    _lockTimer?.cancel();
    _lockTimer = Timer(const Duration(milliseconds: 600), () {
      if (_gates == 0) state = false;
    });
  }

  void unlock() {
    promptOpen = false;
    state = true;
  }
}

final adminAccessProvider = NotifierProvider<AdminAccess, bool>(
  AdminAccess.new,
);

/// Garde d'accès commune aux routes `/admin/**`.
class AdminGate extends ConsumerStatefulWidget {
  const AdminGate({super.key, required this.location, required this.child});

  /// Chemin courant de la route admin affichée.
  final String location;
  final Widget child;

  @override
  ConsumerState<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends ConsumerState<AdminGate> {
  late final AdminAccess _access;

  @override
  void initState() {
    super.initState();
    _access = ref.read(adminAccessProvider.notifier);
    _access.attach();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestAccess());
  }

  @override
  void dispose() {
    _access.detach();
    super.dispose();
  }

  bool get _isAdminRoute =>
      widget.location == AppRoutes.admin ||
      widget.location.startsWith('${AppRoutes.admin}/');

  Future<void> _requestAccess() async {
    if (!mounted || !_isAdminRoute) return;
    if (ref.read(adminAccessProvider)) return;
    if (_access.promptOpen) return;

    _access.promptOpen = true;
    bool verified = false;
    try {
      verified =
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const AdminPasswordDialog(),
          ) ??
          false;
    } catch (_) {
      verified = false;
    } finally {
      _access.promptOpen = false;
    }

    if (!mounted) return;
    if (verified) {
      _access.unlock();
    } else {
      _leave();
    }
  }

  /// Quitte le volet sans jamais laisser la pile de navigation incohérente.
  void _leave() {
    if (!mounted) return;
    if (_isAdminRoute &&
        widget.location == AppRoutes.admin &&
        context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  /// Bouton retour du téléphone : on revient d'abord à l'accueil du volet,
  /// puis on quitte l'administration depuis cet accueil.
  void _handleBack() {
    if (!_isAdminRoute) return;
    if (widget.location != AppRoutes.admin) {
      context.go(AppRoutes.admin);
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(adminAccessProvider)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(appText(context, 'Administration', 'Administration')),
        ),
        body: const Center(child: HekiLoader(size: 54)),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: widget.child,
    );
  }
}

class AdminPasswordDialog extends ConsumerStatefulWidget {
  const AdminPasswordDialog({super.key});

  @override
  ConsumerState<AdminPasswordDialog> createState() =>
      _AdminPasswordDialogState();
}

class _AdminPasswordDialogState extends ConsumerState<AdminPasswordDialog> {
  final _passwordController = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await ref.read(verifyPasswordProvider)(_passwordController.text);
      if (mounted) Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = appText(
            context,
            'Vérification impossible. Réessayez.',
            'Verification failed. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      appText(context, 'Accès administrateur', 'Administrator access'),
    ),
    content: TextField(
      controller: _passwordController,
      autofocus: true,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) {
        if (!_checking) _verify();
      },
      decoration: InputDecoration(
        labelText: appText(context, 'Mot de passe', 'Password'),
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: _checking ? null : () => Navigator.of(context).pop(false),
        child: Text(appText(context, 'Annuler', 'Cancel')),
      ),
      if (_checking)
        const SizedBox(
          width: 56,
          height: 48,
          child: Center(child: HekiLoader(size: 30)),
        )
      else
        FilledButton(
          onPressed: _verify,
          child: Text(appText(context, 'Continuer', 'Continue')),
        ),
    ],
  );
}

Future<void> showAdminMessage(
  BuildContext context,
  String title,
  String message, {
  IconData? icon,
  Color? color,
}) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    icon: icon == null ? null : Icon(icon, color: color),
    title: Text(title),
    content: Text(message),
    actions: [
      FilledButton(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: const Text('OK'),
      ),
    ],
  ),
);

String shortId(String id) => id.length > 8 ? id.substring(0, 8) : id;

class AdminPaymentInput {
  const AdminPaymentInput(this.amount, this.method);
  final int amount;
  final String method;
}

class RecordAdminPaymentDialog extends StatefulWidget {
  const RecordAdminPaymentDialog({super.key, required this.balanceDue});
  final int balanceDue;

  @override
  State<RecordAdminPaymentDialog> createState() =>
      _RecordAdminPaymentDialogState();
}

class _RecordAdminPaymentDialogState extends State<RecordAdminPaymentDialog> {
  final _amountController = TextEditingController();
  String _method = 'MOBILE_MONEY';
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0 || amount > widget.balanceDue) {
      setState(() {
        _error = amount == null || amount <= 0
            ? appText(
                context,
                'Saisissez un montant valide.',
                'Enter a valid amount.',
              )
            : appText(
                context,
                'Le montant dépasse le solde dû.',
                'The amount exceeds the balance due.',
              );
      });
      return;
    }
    Navigator.of(context).pop(AdminPaymentInput(amount, _method));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      appText(context, 'Enregistrer un paiement', 'Record a payment'),
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${appText(context, 'Reste dû', 'Balance due')} : ${formatFcfa(widget.balanceDue)}',
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amountController,
          autofocus: true,
          keyboardType: TextInputType.number,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: appText(
              context,
              'Montant reçu (FCFA)',
              'Amount received (FCFA)',
            ),
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _method,
          decoration: InputDecoration(
            labelText: appText(context, 'Moyen de paiement', 'Payment method'),
          ),
          items: [
            DropdownMenuItem(
              value: 'MOBILE_MONEY',
              child: Text(appText(context, 'Mobile Money', 'Mobile money')),
            ),
            DropdownMenuItem(
              value: 'CASH',
              child: Text(appText(context, 'Espèces', 'Cash')),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _method = value);
          },
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(appText(context, 'Annuler', 'Cancel')),
      ),
      FilledButton(
        onPressed: _submit,
        child: Text(appText(context, 'Enregistrer', 'Save payment')),
      ),
    ],
  );
}
