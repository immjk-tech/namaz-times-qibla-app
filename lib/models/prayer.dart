/// The six daily times shown in the app.
enum Prayer {
  fajr('Fajr', 'فجر'),
  sunrise('Sunrise', 'شروق'),
  dhuhr('Dhuhr', 'ظهر'),
  asr('Asr', 'عصر'),
  maghrib('Maghrib', 'مغرب'),
  isha('Isha', 'عشاء');

  const Prayer(this.label, this.arabic);

  final String label;
  final String arabic;

  /// Sunrise is not a prayer, so it has no alert and no manual adjustment.
  static const List<Prayer> obligatory = <Prayer>[
    fajr,
    dhuhr,
    asr,
    maghrib,
    isha,
  ];
}
