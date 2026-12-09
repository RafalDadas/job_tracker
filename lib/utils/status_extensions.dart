import '../models/job_offer.dart';

extension StatusX on Status {
  String get label {
    switch (this) {
      case Status.saved:
        return 'Saved';
      case Status.applied:
        return 'Applied';
      case Status.interview:
        return 'Interview';
      case Status.rejected:
        return 'Rejected';
      case Status.offer:
        return 'Offer';
    }
  }
}
