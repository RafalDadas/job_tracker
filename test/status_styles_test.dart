import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:job_tracker/models/job_offer.dart';
import 'package:job_tracker/widgets/status_styles.dart';

void main() {
  test('Status saved returns correct color', () {
    expect(Status.saved.color, Colors.grey.shade300);
  });

  test('Status applied returns correct color', () {
    expect(Status.applied.color, Colors.blue.shade100);
  });

  test('Status interview returns correct color', () {
    expect(Status.interview.color, Colors.orange.shade100);
  });

  test('Status rejected returns correct color', () {
    expect(Status.rejected.color, Colors.red.shade100);
  });

  test('Status offer returns correct color', () {
    expect(Status.offer.color, Colors.green.shade100);
  });
}
