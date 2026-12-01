import 'package:flutter/widgets.dart';

String appText(BuildContext context, String french, String english) =>
    Localizations.localeOf(context).languageCode == 'en' ? english : french;

String localizedCatalogLabel(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'en') return value;
  const translations = <String, String>{
    'Lavage': 'Laundry',
    'Repassage': 'Ironing',
    'Pressing': 'Laundry & ironing',
    'Nettoyage à sec': 'Dry cleaning',
    'Linge de maison': 'Home linen',
    'Boubou brodé': 'Embroidered boubou',
    'Chemise': 'Shirt',
    'Chemise (repassage seul)': 'Shirt (ironing only)',
    'Costume 2 pièces': '2-piece suit',
    'Couette (2 places)': 'Double duvet',
    'Drap de lit': 'Bed sheet',
    'Jean': 'Jeans',
    'Pantalon': 'Trousers',
    'Pantalon (repassage seul)': 'Trousers (ironing only)',
    'Pull / Gilet': 'Sweater / cardigan',
    'Rideau': 'Curtain',
    'Robe': 'Dress',
    'T-shirt': 'T-shirt',
    'Veste / Blazer': 'Jacket / blazer',
  };
  return translations[value] ?? value;
}

String localizedCatalogDescription(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'en') return value;
  const translations = <String, String>{
    'Lavage en machine, séchage inclus.': 'Machine wash and drying included.',
    'Repassage soigné, plis nets.': 'Careful ironing with crisp creases.',
    'Lavage et repassage complets.': 'Full laundry and ironing service.',
    'Pour les tissus délicats et les costumes.':
        'For delicate fabrics and suits.',
    'Couettes, draps et rideaux.': 'Duvets, sheets and curtains.',
  };
  return translations[value] ?? value;
}

String localizedPaymentMethod(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'en') return value;
  const translations = <String, String>{
    'Espèces': 'Cash',
    'Espèces au ramassage': 'Cash on pickup',
    'Espèces à la livraison': 'Cash on delivery',
  };
  return translations[value] ?? value;
}
