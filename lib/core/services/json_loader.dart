import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../shared/models/checklist_item.dart';
import '../../shared/models/city.dart';
import '../../shared/models/city_event.dart';
import '../../shared/models/crisis_line.dart';
import '../../shared/models/culture_card.dart';
import '../../shared/models/hostel.dart';
import '../../shared/models/phrase.dart';
import '../../shared/models/university.dart';
import '../config/constants.dart';

/// Loads the curated JSON content bundled in assets/data.
class JsonLoader {
  Future<List<T>> _load<T>(
    String path,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final raw = await rootBundle.loadString(path);
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => parse(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<City>> cities() => _load(Constants.citiesFile, City.fromJson);
  Future<List<University>> universities() =>
      _load(Constants.universitiesFile, University.fromJson);
  Future<List<Hostel>> hostels() => _load(Constants.hostelsFile, Hostel.fromJson);
  Future<List<ChecklistItem>> checklistTemplates() =>
      _load(Constants.checklistFile, ChecklistItem.fromJson);
  Future<List<CultureCard>> cultureCards() =>
      _load(Constants.cultureFile, CultureCard.fromJson);
  Future<List<Phrase>> phrases() => _load(Constants.phrasesFile, Phrase.fromJson);
  Future<List<CityEvent>> events() =>
      _load(Constants.eventsFile, CityEvent.fromJson);
  Future<List<CrisisLine>> crisisLines() =>
      _load(Constants.crisisFile, CrisisLine.fromJson);
}
