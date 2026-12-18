import 'package:material_ui/material_ui.dart';

import '../controllers/job_controller.dart';
import '../models/job_offer.dart';
import '../repositories/job_repository.dart';
import '../repositories/sqlite_job_repository.dart';
import '../screens/job_details_screen.dart';
import '../services/job_database.dart';
import '../utils/job_filter.dart';
import '../utils/status_extensions.dart';
import '../widgets/job_statistics.dart';
import '../widgets/status_styles.dart';
import 'add_job_screen.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({super.key, this.repository});

  final JobRepository? repository;

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  late final JobController controller;

  JobSortOption jobSortOption = JobSortOption.company;
  SortDirection sortDirection = SortDirection.ascending;
  List<Status?> statusOptions = [null, ...Status.values];
  String searchQuery = '';
  Status? selectedStatus;

  List<JobOffer> get filteredJobs {
    List<JobOffer> filtered = filterJobs(
      controller.jobs,
      searchQuery,
      selectedStatus,
    );

    return sortJobs(filtered, jobSortOption, direction: sortDirection);
  }

  int countByStatus(Status status) {
    return controller.jobs.where((JobOffer job) => job.status == status).length;
  }

  Future<void> _loadJobsFromController() async {
    await controller.loadJobs();
  }

  @override
  void initState() {
    super.initState();
    controller = JobController(
      widget.repository ?? SqliteJobRepository(JobDatabase()),
    );

    controller.addListener(_onControllerChanged);

    _loadJobsFromController();
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    controller.dispose();

    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;

    setState(() {});
  }

  Widget _buildJobCards() {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (controller.errorMessage != null) {
      return Center(child: Text('Error: ${controller.errorMessage}'));
    } else if (controller.jobs.isEmpty) {
      return const Center(child: Text('No jobs yet.'));
    } else if (filteredJobs.isEmpty) {
      return const Center(child: Text('No jobs match this filter.'));
    } else {
      return ListView.builder(
        itemCount: filteredJobs.length,
        itemBuilder: (BuildContext context, int index) {
          final JobOffer job = filteredJobs[index];

          return JobCard(
            job: job,
            onChanged: (JobOffer newJobOffer) async {
              try {
                await controller.updateJob(newJobOffer);
              } catch (e) {
                if (!context.mounted) return;
                _showError('Error updating job: $e');
              }
            },
            onDismissed: () {},
            confirmDismiss: () async {
              final bool? confirm = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm Delete'),
                    content: const Text(
                      'Are you sure you want to delete this job?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },
                        child: const Text('Delete'),
                      ),
                    ],
                  );
                },
              );
              if (confirm == true) {
                try {
                  await controller.deleteJob(job.id!);
                } catch (e) {
                  if (!context.mounted) return false;
                  _showError('Error deleting job: $e');
                  return false;
                }
              }
              return confirm ?? false;
            },
          );
        },
      );
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Tracker')),
      body: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search company, position or location',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (String value) {
              setState(() {
                searchQuery = value;
              });
            },
          ),
          DropdownButton<Status?>(
            value: selectedStatus,
            items: statusOptions.map((Status? status) {
              return DropdownMenuItem<Status?>(
                value: status,
                child: Text(status?.label ?? 'All'),
              );
            }).toList(),
            onChanged: (Status? newValue) {
              setState(() {
                selectedStatus = newValue;
              });
            },
          ),
          DropdownButton<JobSortOption>(
            value: jobSortOption,
            items: JobSortOption.values.map((JobSortOption option) {
              return DropdownMenuItem<JobSortOption>(
                value: option,
                child: Text(option.name),
              );
            }).toList(),
            onChanged: (JobSortOption? newValue) {
              if (newValue == null) return;

              setState(() {
                jobSortOption = newValue;
              });
            },
          ),
          DropdownButton<SortDirection>(
            value: sortDirection,
            items: const [
              DropdownMenuItem(
                value: SortDirection.ascending,
                child: Text('Ascending (A-Z)'),
              ),
              DropdownMenuItem(
                value: SortDirection.descending,
                child: Text('Descending (Z-A)'),
              ),
            ],
            onChanged: (SortDirection? newValue) {
              if (newValue == null) return;

              setState(() {
                sortDirection = newValue;
              });
            },
          ),
          JobStatistics(jobs: controller.jobs),
          Expanded(child: _buildJobCards()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            final JobOffer? newJob = await Navigator.of(context).push<JobOffer>(
              MaterialPageRoute(
                builder: (BuildContext context) => AddJobScreen(),
              ),
            );

            if (newJob != null) {
              await controller.addJob(newJob);
            }
          } catch (e) {
            if (!context.mounted) return;
            _showError('Error adding job: $e');
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.onChanged,
    required this.onDismissed,
    required this.confirmDismiss,
  });

  final JobOffer job;
  final ValueChanged<JobOffer> onChanged;
  final VoidCallback onDismissed;
  final Future<bool> Function() confirmDismiss;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(job.id),
      confirmDismiss: (DismissDirection direction) {
        return confirmDismiss();
      },
      onDismissed: (DismissDirection direction) {
        onDismissed();
      },
      child: InkWell(
        onTap: () async {
          final JobOffer? updatedJob = await Navigator.of(context)
              .push<JobOffer>(
                MaterialPageRoute(
                  builder: (BuildContext context) => JobDetailsScreen(job: job),
                ),
              );
          if (updatedJob != null) {
            onChanged(updatedJob);
          }
        },
        child: Card(
          child: Column(
            children: [
              Text(job.position),
              Text(job.company),
              Text(job.location),
              Chip(
                label: Text(job.status.label),
                backgroundColor: job.status.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
