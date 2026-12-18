import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/models/job_offer.dart';
import 'package:job_tracker/utils/job_filter.dart';

void main() {
  test('filterJobs finds job by company', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
      JobOffer(
        company: 'Microsoft',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = filterJobs(jobs, 'google', null);

    expect(result.length, 1);
    expect(result.first.company, 'Google');
  });

  test('filterJobs filters jobs by status', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
      JobOffer(
        company: 'Microsoft',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = filterJobs(jobs, '', Status.applied);

    expect(result.length, 1);
    expect(result.first.status, Status.applied);
  });

  test('filterJobs returns all jobs when status is not selected', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
      JobOffer(
        company: 'Microsoft',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = filterJobs(jobs, '', null);

    expect(result.length, 2);
  });

  test('sortJobs sorts jobs by company', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Microsoft',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
    ];

    final List<JobOffer> result = sortJobs(jobs, JobSortOption.company);

    expect(result.first.company, 'Google');
    expect(result.last.company, 'Microsoft');
  });

  test('sortJobs sorts jobs by position', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Company A',
        position: 'Senior Flutter Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Company B',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
    ];

    final List<JobOffer> result = sortJobs(jobs, JobSortOption.position);

    expect(result.first.position, 'Dart Developer');
    expect(result.last.position, 'Senior Flutter Developer');
  });

  test('sortJobs sorts companies case-insensitively', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'google',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Apple',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Microsoft',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = sortJobs(jobs, JobSortOption.company);

    expect(result.map((job) => job.company).toList(), [
      'Apple',
      'google',
      'Microsoft',
    ]);
  });

  test('sortJobs sorts positions case-insensitively', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Company A',
        position: 'flutter Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Company B',
        position: 'Android Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Company C',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = sortJobs(jobs, JobSortOption.position);

    expect(result.map((JobOffer job) => job.position).toList(), [
      'Android Developer',
      'Dart Developer',
      'flutter Developer',
    ]);
  });

  test('sortJobs sorts companies in descending order', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Google',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Apple',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Microsoft',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = sortJobs(
      jobs,
      JobSortOption.company,
      direction: SortDirection.descending,
    );

    expect(result.map((JobOffer job) => job.company).toList(), [
      'Microsoft',
      'Google',
      'Apple',
    ]);
  });

  test('sortJobs sorts positions in descending order', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Company A',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Company B',
        position: 'Android Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Company C',
        position: 'Dart Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = sortJobs(
      jobs,
      JobSortOption.position,
      direction: SortDirection.descending,
    );

    expect(result.map((JobOffer job) => job.position).toList(), [
      'Flutter Developer',
      'Dart Developer',
      'Android Developer',
    ]);
  });

  test('sortJobs defaults to ascending order', () {
    final List<JobOffer> jobs = [
      JobOffer(
        company: 'Microsoft',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
      JobOffer(
        company: 'Apple',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ];

    final List<JobOffer> result = sortJobs(jobs, JobSortOption.company);

    expect(result.map((JobOffer job) => job.company).toList(), [
      'Apple',
      'Microsoft',
    ]);
  });
}
