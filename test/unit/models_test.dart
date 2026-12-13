import 'package:dormy/shared/models/university.dart';
import 'package:dormy/shared/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('University parses sub campuses', () {
    final u = University.fromJson({
      'id': 'u1',
      'cityId': 'c1',
      'name': 'Uni',
      'subCampuses': [
        {'id': 's1', 'name': 'North'}
      ],
    });
    expect(u.subCampuses.single.name, 'North');
  });

  test('UserProfile round-trips through JSON', () {
    const p = UserProfile(
        name: 'Ayesha', cityId: 'lahore', completedTaskIds: {'a', 'b'});
    final back = UserProfile.fromJson(p.toJson());
    expect(back.name, 'Ayesha');
    expect(back.completedTaskIds, {'a', 'b'});
  });
}
