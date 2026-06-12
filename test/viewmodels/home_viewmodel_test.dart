import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/ui/views/home/home_viewmodel.dart';

import '../helpers/test_helpers.dart';

void main() {
  HomeViewModel getModel() => HomeViewModel();

  group('HomeViewModelTest -', () {
    setUp(() => registerServices());
    tearDown(() => locator.reset());

    group('initialIndex -', () {
      test('When initialized, currentIndex should be 0', () {
        final model = getModel();
        expect(model.currentIndex, 0);
      });
    });

    group('setIndex -', () {
      test('When setIndex is called with 1, currentIndex should be 1', () {
        final model = getModel();
        model.setIndex(1);
        expect(model.currentIndex, 1);
      });

      test('When setIndex is called with 2, currentIndex should be 2', () {
        final model = getModel();
        model.setIndex(2);
        expect(model.currentIndex, 2);
      });
    });
  });
}
