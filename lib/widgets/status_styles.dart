import 'package:material_ui/material_ui.dart';

import '../models/job_offer.dart';

extension StatusStyleX on Status {
  Color get color {
    switch (this) {
      case Status.saved:
        return Colors.grey.shade300;
      case Status.applied:
        return Colors.blue.shade100;
      case Status.interview:
        return Colors.orange.shade100;
      case Status.rejected:
        return Colors.red.shade100;
      case Status.offer:
        return Colors.green.shade100;
    }
  }
}
