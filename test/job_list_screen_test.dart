import 'package:flutter_test/flutter_test.dart';
import 'package:job_tracker/utils/job_filter.dart';
import 'package:job_tracker/models/job_offer.dart';
import 'package:job_tracker/repositories/job_repository.dart';
import 'package:job_tracker/screens/job_list_screen.dart';
import 'package:material_ui/material_ui.dart';

class FakeJobRepository implements JobRepository {
  final List<JobOffer> jobs = [];
  int nextId = 1;
  bool shouldThrowOnGetJobs = false;
  bool shouldThrowOnInsertJob = false;
  bool shouldThrowOnUpdateJob = false;
  bool shouldThrowOnDeleteJob = false;

  @override
  Future<List<JobOffer>> getJobs() async {
    if (shouldThrowOnGetJobs) {
      throw Exception('Database error');
    }

    return jobs;
  }

  @override
  Future<int> insertJob(JobOffer job) async {
    if (shouldThrowOnInsertJob) {
      throw Exception('Insert error');
    }

    final int id = nextId++;
    jobs.add(job.copyWith(id: id));
    return id;
  }

  @override
  Future<int> updateJob(JobOffer job) async {
    if (shouldThrowOnUpdateJob) {
      throw Exception('Update error');
    }

    final int index = jobs.indexWhere((JobOffer item) => item.id == job.id);

    if (index != -1) {
      jobs[index] = job;
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteJob(int id) async {
    if (shouldThrowOnDeleteJob) {
      throw Exception('Delete error');
    }

    final int initialLength = jobs.length;

    jobs.removeWhere((JobOffer job) => job.id == id);

    return initialLength - jobs.length;
  }
}

void main() {
  testWidgets('JobListScreen displays jobs loaded from repository', (
    WidgetTester tester,
  ) async {
    final FakeJobRepository repository = FakeJobRepository();

    repository.jobs.add(
      JobOffer(
        id: 1,
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: JobListScreen(repository: repository)),
    );

    await tester.pumpAndSettle();

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Warsaw'), findsOneWidget);
  });

  testWidgets('JobListScreen updates statistics after adding a job', (
    WidgetTester tester,
  ) async {
    final FakeJobRepository repository = FakeJobRepository();

    await tester.pumpWidget(
      MaterialApp(home: JobListScreen(repository: repository)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Position'),
      'Flutter Developer',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Company'),
      'Google',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Warsaw',
    );

    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Warsaw'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Saved'), findsNWidgets(2));
    expect(find.text('1'), findsNWidgets(2));
  });

  testWidgets('JobListScreen updates statistics after deleting a job', (
    WidgetTester tester,
  ) async {
    final FakeJobRepository repository = FakeJobRepository();

    repository.jobs.add(
      JobOffer(
        id: 1,
        company: 'Google',
        position: 'Flutter Developer',
        location: 'Warsaw',
        status: Status.applied,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: JobListScreen(repository: repository)),
    );

    await tester.pumpAndSettle();

    await tester.drag(find.text('Flutter Developer'), const Offset(-500, 0));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Google'), findsNothing);
    expect(find.text('Flutter Developer'), findsNothing);
    expect(find.text('Warsaw'), findsNothing);
  });

  testWidgets('JobListScreen sorts jobs in descending order', (
    WidgetTester tester,
  ) async {
    final FakeJobRepository repository = FakeJobRepository();

    repository.jobs.addAll([
      JobOffer(
        id: 1,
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
        id: 3,
        company: 'Microsoft',
        position: 'Developer',
        location: 'Warsaw',
        status: Status.saved,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: JobListScreen(repository: repository)),
    );

    await tester.pumpAndSettle();

    final Finder sortDirectionDropdown = find.byType(
      DropdownButton<SortDirection>,
    );

    expect(sortDirectionDropdown, findsOneWidget);

    await tester.tap(sortDirectionDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Descending (Z-A)'));
    await tester.pumpAndSettle();

    final double microsoftPosition = tester
        .getTopLeft(find.text('Microsoft'))
        .dy;
    final double googlePosition = tester.getTopLeft(find.text('Google')).dy;
    final double applePosition = tester.getTopLeft(find.text('Apple')).dy;

    expect(microsoftPosition, lessThan(googlePosition));
    expect(googlePosition, lessThan(applePosition));
  });
}
