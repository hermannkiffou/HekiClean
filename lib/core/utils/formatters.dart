const _weekdays = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

const _weekdaysEn = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Ex. 12500 -> "12 500 FCFA".
String formatFcfa(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('\u00A0');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer\u00A0FCFA';
}

/// Ex. "lundi 9 novembre".
String formatLongDate(DateTime date, {String languageCode = 'fr'}) =>
    languageCode == 'en'
    ? '${_weekdaysEn[date.weekday - 1]}, ${_monthsEn[date.month - 1]} ${date.day}'
    : '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';

/// Ex. "3f2a1b9c" — identifiant court et lisible.
String formatShortId(String id) => id.length > 8 ? id.substring(0, 8) : id;

/// Ex. "14:05".
String formatTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

/// Ex. "9 nov.".
String formatShortDate(DateTime date, {String languageCode = 'fr'}) {
  if (languageCode == 'en') {
    const abbreviations = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${abbreviations[date.month - 1]} ${date.day}';
  }
  final month = _months[date.month - 1];
  final short = month.length <= 4 ? month : '${month.substring(0, 3)}.';
  return '${date.day} $short';
}
