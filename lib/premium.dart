import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

const idPlano = 'premium_anual';

final premium = ValueNotifier<bool>(false);
final aviso = ValueNotifier<String>('');

Future<void> _definir(bool v) async {
  premium.value = v;
  (await SharedPreferences.getInstance()).setBool('premium', v);
}

Future<void> iniciarServicos() async {
  premium.value =
      (await SharedPreferences.getInstance()).getBool('premium') ?? false;
  InAppPurchase.instance.purchaseStream.listen((compras) async {
    for (final c in compras) {
      if (c.productID == idPlano &&
          (c.status == PurchaseStatus.purchased ||
              c.status == PurchaseStatus.restored)) {
        await _definir(true);
      }
      if (c.status == PurchaseStatus.error) aviso.value = 'A compra falhou.';
      if (c.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(c);
      }
    }
  });
  await verificarAssinatura();
}

/// Consulta a Play Store. Sem resposta, mantém o último estado salvo.
Future<void> verificarAssinatura() async {
  try {
    if (!await InAppPurchase.instance.isAvailable()) return;
    final r = await InAppPurchase.instance
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (r.error != null) return;
    final minhas = r.pastPurchases.where((c) =>
        c.productID == idPlano && c.status != PurchaseStatus.pending);
    for (final c in minhas) {
      if (c.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(c);
      }
    }
    await _definir(minhas.isNotEmpty);
  } catch (_) {
    aviso.value = 'Não foi possível consultar a loja.';
  }
}

Future<void> abrirPremium(BuildContext context) async {
  ProductDetails? plano;
  aviso.value = '';
  try {
    final r = await InAppPurchase.instance.queryProductDetails({idPlano});
    if (r.productDetails.isNotEmpty) plano = r.productDetails.first;
  } catch (_) {}
  if (!context.mounted) return;
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => ListenableBuilder(
      listenable: Listenable.merge([premium, aviso]),
      builder: (_, __) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(24),
        children: [
          Text(premium.value
              ? 'Você é Premium. Obrigado!'
              : 'Premium anual. Renova todo ano até você cancelar na Play Store.'),
          if (!premium.value)
            FilledButton(
              onPressed: plano == null
                  ? null
                  : () => InAppPurchase.instance.buyNonConsumable(
                      purchaseParam: PurchaseParam(productDetails: plano!)),
              child: Text(plano == null
                  ? 'Plano indisponível no momento'
                  : 'Assinar por ${plano!.price} por ano'),
            ),
          TextButton(
            onPressed: () async {
              await verificarAssinatura();
              if (!premium.value && aviso.value.isEmpty) {
                aviso.value = 'Nenhuma assinatura encontrada.';
              }
            },
            child: const Text('Restaurar compra'),
          ),
          Text(aviso.value, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
