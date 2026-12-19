import 'dart:ui';

class SupportedCity {
  const SupportedCity({
    required this.nameEn,
    required this.nameUr,
    required this.lat,
    required this.lng,
  });

  final String nameEn;
  final String nameUr;
  final double lat;
  final double lng;

  String localizedName(Locale locale) {
    return locale.languageCode == 'ur' ? nameUr : nameEn;
  }
}

const List<SupportedCity> supportedCities = <SupportedCity>[
  SupportedCity(
    nameEn: 'Lahore',
    nameUr: 'لاہور',
    lat: 31.5204,
    lng: 74.3587,
  ),
  SupportedCity(
    nameEn: 'Faisalabad',
    nameUr: 'فیصل آباد',
    lat: 31.4504,
    lng: 73.1350,
  ),
  SupportedCity(
    nameEn: 'Multan',
    nameUr: 'ملتان',
    lat: 30.1575,
    lng: 71.5249,
  ),
  SupportedCity(
    nameEn: 'Sahiwal',
    nameUr: 'ساہیوال',
    lat: 30.6682,
    lng: 73.1114,
  ),
  SupportedCity(
    nameEn: 'Bahawalpur',
    nameUr: 'بہاولپور',
    lat: 29.3544,
    lng: 71.6911,
  ),
  SupportedCity(
    nameEn: 'Rahim Yar Khan',
    nameUr: 'رحیم یار خان',
    lat: 28.4212,
    lng: 70.2989,
  ),
  SupportedCity(
    nameEn: 'Sargodha',
    nameUr: 'سرگودھا',
    lat: 32.0836,
    lng: 72.6711,
  ),
  SupportedCity(
    nameEn: 'Okara',
    nameUr: 'اوکاڑہ',
    lat: 30.8138,
    lng: 73.4534,
  ),
  SupportedCity(
    nameEn: 'Gujranwala',
    nameUr: 'گوجرانوالہ',
    lat: 32.1877,
    lng: 74.1945,
  ),
  SupportedCity(
    nameEn: 'Sialkot',
    nameUr: 'سیالکوٹ',
    lat: 32.4945,
    lng: 74.5229,
  ),
  SupportedCity(
    nameEn: 'Rawalpindi',
    nameUr: 'راولپنڈی',
    lat: 33.5651,
    lng: 73.0169,
  ),
  SupportedCity(
    nameEn: 'Islamabad',
    nameUr: 'اسلام آباد',
    lat: 33.6844,
    lng: 73.0479,
  ),
  SupportedCity(
    nameEn: 'Peshawar',
    nameUr: 'پشاور',
    lat: 34.0151,
    lng: 71.5249,
  ),
  SupportedCity(
    nameEn: 'Mardan',
    nameUr: 'مردان',
    lat: 34.1986,
    lng: 72.0404,
  ),
  SupportedCity(
    nameEn: 'Hyderabad',
    nameUr: 'حیدرآباد',
    lat: 25.3960,
    lng: 68.3578,
  ),
  SupportedCity(
    nameEn: 'Sukkur',
    nameUr: 'سکھر',
    lat: 27.7052,
    lng: 68.8574,
  ),
  SupportedCity(
    nameEn: 'Larkana',
    nameUr: 'لاڑکانہ',
    lat: 27.5570,
    lng: 68.2028,
  ),
  SupportedCity(
    nameEn: 'Quetta',
    nameUr: 'کوئٹہ',
    lat: 30.1798,
    lng: 66.9750,
  ),
];

SupportedCity? findSupportedCity(String rawName) {
  final trimmed = rawName.trim();
  if (trimmed.isEmpty) return null;
  final lower = trimmed.toLowerCase();
  for (final city in supportedCities) {
    if (city.nameEn.toLowerCase() == lower || city.nameUr == trimmed) {
      return city;
    }
  }
  return null;
}
