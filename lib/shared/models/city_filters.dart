import 'city.dart';
import 'city_event.dart';
import 'hostel.dart';
import 'json_utils.dart';
import 'university.dart';

/// The City object for the user's saved city id (or null if it cannot be found,
/// in which case callers show everything instead of nothing).
City? cityFor(List<City> cities, String? id) {
  if (id == null || id.isEmpty) return null;
  for (final c in cities) {
    if (c.matches(id)) return c;
  }
  return null;
}

/// Items with no city information are shown everywhere rather than hidden.
bool universityInCity(University u, City? city) =>
    city == null || u.cityId.isEmpty || city.matches(u.cityId);

bool eventInCity(CityEvent e, City? city) =>
    city == null || e.cityId.isEmpty || city.matches(e.cityId);

/// A hostel belongs to a city if it names the city directly, or names a
/// university that is in that city.
bool hostelInCity(Hostel h, City? city, List<University> universities) {
  if (city == null) return true;
  if (city.matches(h.cityId)) return true;
  final ref = h.universityId.trim().toLowerCase();
  if (ref.isEmpty) return false;
  for (final u in universities) {
    if (u.cityId.isNotEmpty && city.matches(u.cityId) && u.aliases.contains(ref)) {
      return true;
    }
  }
  return false;
}

bool sameCityId(City? a, City? b) => a != null && b != null && sameId(a.id, b.id);