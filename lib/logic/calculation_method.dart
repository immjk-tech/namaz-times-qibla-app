/// Twilight angles used by different authorities for Fajr and Isha.
enum CalculationMethod {
  karachi('University of Islamic Sciences, Karachi', 18, 18),
  muslimWorldLeague('Muslim World League', 18, 17),
  isna('ISNA (North America)', 15, 15),
  egypt('Egyptian General Authority', 19.5, 17.5),
  ummAlQura('Umm al-Qura, Makkah', 18.5, 0, ishaMinutes: 90),
  dubai('Dubai', 18.2, 18.2),
  kuwait('Kuwait', 18, 17.5),
  qatar('Qatar', 18, 0, ishaMinutes: 90),
  singapore('Singapore / Malaysia / Indonesia', 20, 18);

  const CalculationMethod(
    this.label,
    this.fajrAngle,
    this.ishaAngle, {
    this.ishaMinutes,
  });

  final String label;
  final double fajrAngle;
  final double ishaAngle;

  /// When set, Isha is this many minutes after Maghrib instead of an angle.
  final int? ishaMinutes;

  /// A sensible default for a country (ISO 3166 code).
  static CalculationMethod forCountry(String code) {
    switch (code) {
      case 'PK':
      case 'IN':
      case 'BD':
      case 'AF':
        return karachi;
      case 'US':
      case 'CA':
        return isna;
      case 'EG':
      case 'SD':
      case 'LY':
      case 'SY':
      case 'LB':
        return egypt;
      case 'SA':
        return ummAlQura;
      case 'AE':
        return dubai;
      case 'KW':
        return kuwait;
      case 'QA':
        return qatar;
      case 'SG':
      case 'MY':
      case 'ID':
      case 'BN':
        return singapore;
      default:
        return muslimWorldLeague;
    }
  }
}

/// Juristic school. Only the Asr time differs between them.
enum Madhhab {
  hanafi('Hanafi', 2),
  shafi('Shafi\'i (Standard)', 1),
  hanbali('Hanbali', 1),
  maliki('Maliki', 1);

  const Madhhab(this.label, this.shadowFactor);

  final String label;

  /// Asr starts when an object's shadow is this many times its height
  /// (plus its shadow at noon).
  final int shadowFactor;
}
