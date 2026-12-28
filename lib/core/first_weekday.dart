/// Which day the app's date pickers start their weeks on.
///
/// The week start belongs to a region, not a language: British and American
/// English differ, and so do Portuguese in Portugal and French in Canada.
/// The app's own locale carries no region (English is just `en`), so
/// [system] looks at the device's region instead of the app language.
enum FirstWeekday {
  /// The device's region decides.
  system(null),
  monday(DateTime.monday),
  sunday(DateTime.sunday),
  saturday(DateTime.saturday);

  const FirstWeekday(this.weekday);

  /// [DateTime.monday]..[DateTime.sunday], or null for [system].
  final int? weekday;
}

// Unicode CLDR 49 `weekData.firstDay`. Regions not listed start on Monday.
const _sundayRegions = {
  'AG', 'AS', 'BD', 'BR', 'BS', 'BT', 'BW', 'BZ', 'CA', 'CO', 'DM', 'DO', //
  'ET', 'GT', 'GU', 'HK', 'HN', 'ID', 'IL', 'IN', 'IS', 'JM', 'JP', 'KE',
  'KH', 'KR', 'LA', 'MH', 'MM', 'MO', 'MT', 'MX', 'MZ', 'NI', 'NP', 'PA',
  'PE', 'PH', 'PK', 'PR', 'PT', 'PY', 'SA', 'SG', 'SV', 'TH', 'TT', 'TW',
  'UM', 'US', 'VE', 'VI', 'WS', 'YE', 'ZA', 'ZW',
};
const _saturdayRegions = {
  'AF', 'BH', 'DJ', 'DZ', 'EG', 'IQ', 'IR', 'JO', 'KW', 'LY', 'OM', 'QA', //
  'SD', 'SY',
};

/// The first day of the week ([DateTime.monday]..[DateTime.sunday]) in the
/// region [countryCode], or null when no region is known.
int? firstWeekdayOfRegion(String? countryCode) {
  final region = countryCode?.toUpperCase();
  // Not a country: none, or an area such as Latin America (`419`).
  if (region == null || region.length != 2) return null;
  if (_sundayRegions.contains(region)) return DateTime.sunday;
  if (_saturdayRegions.contains(region)) return DateTime.saturday;
  if (region == 'MV') return DateTime.friday;
  return DateTime.monday;
}
