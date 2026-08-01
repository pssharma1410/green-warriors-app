import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/state/driver_jobs_state.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_view_model.dart';
import 'package:image_picker/image_picker.dart';

enum _DriverSection { jobs, active, profile }

class DriverJobsPage extends ConsumerStatefulWidget {
  const DriverJobsPage({super.key, this.onLogout});

  final Future<void> Function()? onLogout;

  @override
  ConsumerState<DriverJobsPage> createState() => _DriverJobsPageState();
}

class _DriverJobsPageState extends ConsumerState<DriverJobsPage> {
  _DriverSection _section = _DriverSection.jobs;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(driverJobsViewModelProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(driverJobsViewModelProvider);
    final selected = state.selectedJob;

    ref.listen(driverJobsViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      bottomNavigationBar: selected == null ? _bottomNav() : null,
      body: SafeArea(
        child: switch (state.status) {
          DriverJobsStatus.initial || DriverJobsStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          DriverJobsStatus.failure => _DriverError(
            message: state.errorMessage ?? 'Could not load jobs.',
            onRetry: () =>
                ref.read(driverJobsViewModelProvider.notifier).load(),
          ),
          DriverJobsStatus.ready || DriverJobsStatus.submitting =>
            selected == null
                ? _DriverDashboard(
                    section: _section,
                    state: state,
                    onFilter: ref
                        .read(driverJobsViewModelProvider.notifier)
                        .setFilter,
                    onSelect: (job) => ref
                        .read(driverJobsViewModelProvider.notifier)
                        .selectJob(job.id),
                    onLogout: widget.onLogout,
                  )
                : _DriverJobDetail(
                    job: selected,
                    isBusy: state.isBusy,
                    onBack: ref
                        .read(driverJobsViewModelProvider.notifier)
                        .clearSelection,
                    onPickedUp: () => ref
                        .read(driverJobsViewModelProvider.notifier)
                        .markPickedUp(selected.id),
                    onDelivered: (photoPath, receiverName, notes) => ref
                        .read(driverJobsViewModelProvider.notifier)
                        .confirmDelivery(
                          jobId: selected.id,
                          proofPhotoPath: photoPath,
                          receiverName: receiverName,
                          notes: notes,
                        ),
                  ),
        },
      ),
    );
  }

  Widget _bottomNav() {
    return NavigationBar(
      selectedIndex: _section.index,
      onDestinationSelected: (index) {
        setState(() => _section = _DriverSection.values[index]);
      },
      destinations: const <NavigationDestination>[
        NavigationDestination(
          icon: Icon(Icons.format_list_bulleted),
          label: 'Jobs',
        ),
        NavigationDestination(
          icon: Icon(Icons.location_on_outlined),
          label: 'Active',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}

class _DriverDashboard extends StatelessWidget {
  const _DriverDashboard({
    required this.section,
    required this.state,
    required this.onFilter,
    required this.onSelect,
    required this.onLogout,
  });

  final _DriverSection section;
  final DriverJobsState state;
  final ValueChanged<DriverJobsFilter> onFilter;
  final ValueChanged<DriverJob> onSelect;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    return switch (section) {
      _DriverSection.jobs => _JobsTab(
        state: state,
        onFilter: onFilter,
        onSelect: onSelect,
      ),
      _DriverSection.active => _ActiveTab(
        jobs: state.jobs.where((job) => !job.isDone).toList(),
        onSelect: onSelect,
      ),
      _DriverSection.profile => _DriverProfile(onLogout: onLogout),
    };
  }
}

class _JobsTab extends StatelessWidget {
  const _JobsTab({
    required this.state,
    required this.onFilter,
    required this.onSelect,
  });

  final DriverJobsState state;
  final ValueChanged<DriverJobsFilter> onFilter;
  final ValueChanged<DriverJob> onSelect;

  @override
  Widget build(BuildContext context) {
    final activeCount = state.jobs.where((job) => !job.isDone).length;
    return ListView(
      children: <Widget>[
        Container(
          color: AppColors.operatorAction,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Today · Wed 27 May',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '• On duty',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${state.jobs.length} jobs · $activeCount active',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _DriverFilters(selected: state.filter, onFilter: onFilter),
              const SizedBox(height: AppSpacing.md),
              if (state.visibleJobs.isEmpty)
                const _EmptyDriverState()
              else
                ...state.visibleJobs.map(
                  (job) => _DriverJobCard(job: job, onTap: () => onSelect(job)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DriverFilters extends StatelessWidget {
  const _DriverFilters({required this.selected, required this.onFilter});

  final DriverJobsFilter selected;
  final ValueChanged<DriverJobsFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      children: DriverJobsFilter.values.map((filter) {
        final selectedFilter = selected == filter;
        return ChoiceChip(
          selected: selectedFilter,
          label: Text(_filterLabel(filter)),
          onSelected: (_) => onFilter(filter),
          selectedColor: AppColors.authPrimary,
          labelStyle: TextStyle(
            color: selectedFilter ? Colors.white : AppColors.authPrimary,
            fontWeight: FontWeight.w800,
          ),
        );
      }).toList(),
    );
  }

  String _filterLabel(DriverJobsFilter filter) {
    return switch (filter) {
      DriverJobsFilter.all => 'All',
      DriverJobsFilter.pickups => 'Pickups',
      DriverJobsFilter.deliveries => 'Deliveries',
      DriverJobsFilter.done => 'Done',
    };
  }
}

class _DriverJobCard extends StatelessWidget {
  const _DriverJobCard({required this.job, required this.onTap});

  final DriverJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickup = job.status == DriverJobStatus.assigned;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: const BorderSide(color: AppColors.outlineWarm),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
        title: Row(
          children: <Widget>[
            _Pill(
              label: pickup ? 'Pickup' : 'Delivery',
              color: pickup ? AppColors.operatorAction : AppColors.seed,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              job.jobCode,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const Spacer(),
            Text(
              pickup ? 'Now' : '14:30',
              style: TextStyle(
                color: pickup ? AppColors.operatorAction : AppColors.warning,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                pickup ? job.pickupCity : job.dropNurseryName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.authPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('${job.quantity} plants · ${job.plantName}'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverJobDetail extends StatefulWidget {
  const _DriverJobDetail({
    required this.job,
    required this.isBusy,
    required this.onBack,
    required this.onPickedUp,
    required this.onDelivered,
  });

  final DriverJob job;
  final bool isBusy;
  final VoidCallback onBack;
  final Future<bool> Function() onPickedUp;
  final Future<bool> Function(
    String? photoPath,
    String? receiverName,
    String? notes,
  )
  onDelivered;

  @override
  State<_DriverJobDetail> createState() => _DriverJobDetailState();
}

class _DriverJobDetailState extends State<_DriverJobDetail> {
  final _receiverController = TextEditingController(text: 'Sara — Al Manara');
  final _notesController = TextEditingController(
    text: 'All plants delivered in good condition.',
  );
  String? _photoPath;

  @override
  void dispose() {
    _receiverController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final pickupMode = job.needsPickup;
    return Column(
      children: <Widget>[
        _TopBar(
          title: pickupMode ? job.jobCode : 'Confirm delivery',
          onBack: widget.onBack,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              const _MapPlaceholder(),
              const SizedBox(height: AppSpacing.md),
              if (pickupMode)
                _PickupBody(job: job)
              else
                _DeliveryBody(
                  job: job,
                  photoPath: _photoPath,
                  receiverController: _receiverController,
                  notesController: _notesController,
                  onPickPhoto: _pickPhoto,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.isBusy
                  ? null
                  : () async {
                      if (pickupMode) {
                        await widget.onPickedUp();
                      } else {
                        await widget.onDelivered(
                          _photoPath,
                          _receiverController.text.trim(),
                          _notesController.text.trim(),
                        );
                      }
                    },
              icon: Icon(pickupMode ? Icons.inventory_2_outlined : Icons.check),
              label: Text(pickupMode ? 'Mark picked up' : 'Confirm & complete'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.camera);
    if (image == null) {
      return;
    }
    setState(() => _photoPath = image.path);
  }
}

class _PickupBody extends StatelessWidget {
  const _PickupBody({required this.job});

  final DriverJob job;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _Pill(label: 'Pickup', color: AppColors.operatorAction),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Source nursery — ${job.pickupNurseryName}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        Text('${job.pickupAddressLine ?? job.pickupCity} · 6 km away'),
        const SizedBox(height: AppSpacing.lg),
        _ManifestCard(job: job),
      ],
    );
  }
}

class _DeliveryBody extends StatelessWidget {
  const _DeliveryBody({
    required this.job,
    required this.photoPath,
    required this.receiverController,
    required this.notesController,
    required this.onPickPhoto,
  });

  final DriverJob job;
  final String? photoPath;
  final TextEditingController receiverController;
  final TextEditingController notesController;
  final VoidCallback onPickPhoto;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Photograph the delivered stock at drop-off.'),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: onPickPhoto,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(148),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.camera_alt_outlined),
              const SizedBox(height: AppSpacing.sm),
              Text(
                photoPath == null ? 'Take confirmation photo' : 'Photo ready',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: receiverController,
          decoration: const InputDecoration(
            labelText: 'Receiver name (optional)',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: notesController,
          minLines: 3,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Notes'),
        ),
        const SizedBox(height: AppSpacing.md),
        _ManifestCard(job: job),
      ],
    );
  }
}

class _ManifestCard extends StatelessWidget {
  const _ManifestCard({required this.job});

  final DriverJob job;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Manifest',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                Text(
                  job.plantName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(job.specification ?? job.category),
              ],
            ),
          ),
          Text(
            '× ${job.quantity}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ActiveTab extends StatelessWidget {
  const _ActiveTab({required this.jobs, required this.onSelect});

  final List<DriverJob> jobs;
  final ValueChanged<DriverJob> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: <Widget>[
        const _TopBar(title: 'In transit'),
        const _MapPlaceholder(height: 260),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: jobs.isEmpty
              ? const _EmptyDriverState()
              : Column(
                  children: jobs
                      .map(
                        (job) => _DriverJobCard(
                          job: job,
                          onTap: () => onSelect(job),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class _DriverProfile extends StatelessWidget {
  const _DriverProfile({required this.onLogout});

  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        const _TopBar(title: 'Profile'),
        const SizedBox(height: AppSpacing.lg),
        const ListTile(
          leading: CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text('GreenWarriors driver'),
          subtitle: Text('On duty · Active'),
        ),
        if (onLogout != null)
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          if (onBack != null)
            IconButton(onPressed: onBack, icon: const Icon(Icons.chevron_left))
          else
            const SizedBox(width: 48),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.outlineWarm,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: const Center(
        child: Icon(
          Icons.location_on_outlined,
          color: AppColors.seed,
          size: 30,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyDriverState extends StatelessWidget {
  const _EmptyDriverState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Center(child: Text('No driver jobs here yet.')),
    );
  }
}

class _DriverError extends StatelessWidget {
  const _DriverError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
