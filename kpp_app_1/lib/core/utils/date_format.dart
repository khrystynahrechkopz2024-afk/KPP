/// Форматування дат українською без сторонніх бібліотек.
class DateFormatUa {
  DateFormatUa._();

  static const _months = [
    'січ.', 'лют.', 'бер.', 'квіт.', 'трав.', 'черв.',
    'лип.', 'серп.', 'вер.', 'жовт.', 'лист.', 'груд.',
  ];

  static const _weekdays = [
    'Понеділок', 'Вівторок', 'Середа', 'Четвер', 'П\'ятниця', 'Субота', 'Неділя',
  ];

  static const _monthsGenitive = [
    'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
    'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня',
  ];

  /// 12 груд. 2026
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// 14:05
  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// 12 груд. 2026, 14:05
  static String dateTime(DateTime d) => '${date(d)}, ${time(d)}';

  /// Середа, 9 грудня
  static String today(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_monthsGenitive[d.month - 1]}';

  static String day(DateTime d) => d.day.toString();
  static String shortMonth(DateTime d) => _months[d.month - 1];
}
