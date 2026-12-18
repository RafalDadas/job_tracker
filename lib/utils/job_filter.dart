import '../models/job_offer.dart';

enum JobSortOption { company, position }

enum SortDirection { ascending, descending }

List<JobOffer> filterJobs(
  List<JobOffer> jobs,
  String searchQuery,
  Status? selectedStatus,
) {
  final String query = searchQuery.toLowerCase();

  return jobs.where((JobOffer job) {
    final bool matchesSearch =
        job.position.toLowerCase().contains(query) ||
        job.location.toLowerCase().contains(query) ||
        job.company.toLowerCase().contains(query);

    final bool matchesStatus =
        selectedStatus == null || job.status == selectedStatus;

    return matchesSearch && matchesStatus;
  }).toList();
}

List<JobOffer> sortJobs(
  List<JobOffer> jobs,
  JobSortOption sortOption, {
  SortDirection direction = SortDirection.ascending,
}) {
  final List<JobOffer> sortedJobs = [...jobs];

  sortedJobs.sort((JobOffer a, JobOffer b) {
    final int comparison = switch (sortOption) {
      JobSortOption.company => a.company.toLowerCase().compareTo(
        b.company.toLowerCase(),
      ),
      JobSortOption.position => a.position.toLowerCase().compareTo(
        b.position.toLowerCase(),
      ),
    };

    return direction == SortDirection.ascending ? comparison : -comparison;
  });

  return sortedJobs;
}
