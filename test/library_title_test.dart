import 'package:flutter_test/flutter_test.dart';

import 'package:project_uas_daniel_onlinelibrary/models/library_title.dart';

void main() {
  test('reads borrowing availability from the catalog API', () {
    final title = LibraryTitle.fromJson({
      'id': 12,
      'title': 'Letters from the Stars',
      'author': 'Aster Studio',
      'available_copies': 3,
      'borrowing_enabled': 0,
    });

    expect(title.borrowingEnabled, isFalse);
    expect(title.availableCopies, 3);
  });
}
