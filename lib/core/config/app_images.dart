class AppImages {
  AppImages._();

  static const _blob = 'assets/images/blobman';
  static const _mascot = 'assets/images/mascot';
  static const universities = 'assets/images/universities';

  static const book = '$_blob/book.png';
  static const city = '$_blob/city.png';
  static const people = '$_blob/people.png';
  static const confused = '$_blob/o_confused.png';
  static const cooking = '$_blob/o_cooking.png';
  static const groupCelebrate = '$_blob/o_group_celebrate.png';
  static const groupStudy = '$_blob/o_group_study.png';
  static const judge = '$_blob/o_judge.png';
  static const motivated = '$_blob/o_motivated.png';
  static const offerCoffee = '$_blob/o_offer_coffee.png';
  static const studySleep = '$_blob/o_study_sleep.png';
  static const studyStress = '$_blob/o_study_stress.png';

  static const mascot = '$_mascot/mascot.png';
  static const guyAppear = '$_mascot/guy_appear.png';

  /// Tried in order; first one that exists wins.
  static const logoCandidates = [
    '$_mascot/logo.png',
    '$_blob/logo.jpg',
    '$_blob/logo.png',
  ];
}