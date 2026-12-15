class Constants {
  Constants._();

  static const appName = 'Dormy';

  // Data files
  static const dataDir = 'assets/data';
  static const citiesFile = '$dataDir/cities.json';
  static const universitiesFile = '$dataDir/universities.json';
  static const hostelsFile = '$dataDir/hostels.json';
  static const checklistFile = '$dataDir/checklist_templates.json';
  static const cultureFile = '$dataDir/culture_cards.json';
  static const phrasesFile = '$dataDir/phrases.json';
  static const eventsFile = '$dataDir/curated_events.json';
  static const crisisFile = '$dataDir/crisis_lines.json';

  // Images / Rive
  static const imgDir = 'assets/images';
  static const logo = '$imgDir/blobman/logo.png';
  static const mascotRive = 'assets/rive/mascot.riv';
  // PNG shown if the .riv is missing or fails to load. Rename your file or edit this.
  static const mascotPng = '$imgDir/mascot/mascot.png';
  static const appVersion = '0.2.0';
  static const supportEmail = 'ayesha.7002.r@gmail.com';

  // Fonts
  static const urduFont = 'NotoNastaliqUrdu';

  // Hive
  static const profileBox = 'profile_box';
  static const profileKey = 'profile';
  static const cacheBox = 'cache_box';

  // Gemini
  static const geminiModel = 'gemini-1.5-flash';
}
