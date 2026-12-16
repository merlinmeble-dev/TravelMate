import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  // TC004 - Date validation
  test('TC004 - Invalid date validation', () {
    final result = parseDate('31/02/2027');

    expect(result, isNull);
  });

  // TC012 - Activity data conversion
  test('TC012 - Activity data conversion', () {
    final activity = Activity(
      name: 'Visit Eiffel Tower',
      isCompleted: true,
      activityDate: DateTime(2027, 3, 22),
    );

    final map = activity.toMap();

    expect(map['name'], 'Visit Eiffel Tower');
    expect(map['isCompleted'], true);

    final restored = Activity.fromMap(map);

    expect(restored.name, activity.name);
    expect(restored.isCompleted, activity.isCompleted);
    expect(restored.activityDate, activity.activityDate);
  });
}
