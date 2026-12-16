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
  // Names inside mascot.riv.
  static const mascotArtboard = 'Character';
  static const mascotStateMachine = 'InLesson';
  // Optional look tweaks applied when the mascot loads, by input name. Examples
  // (Number inputs): shirt_color 0-6, bg_color 0-10, hair_style 1-3, gender 1-2,
  // eyes_type 1-2, outline 0 or 100. Bool inputs: colourful, flip. Leave empty to keep the file as designed.
  static const Map<String, double> mascotLook = {};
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
