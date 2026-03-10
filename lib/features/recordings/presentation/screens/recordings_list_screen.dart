import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/recording.dart';
import '../cubit/recordings_cubit.dart';
import '../cubit/recordings_state.dart';

class RecordingsListScreen extends StatefulWidget {
  const RecordingsListScreen({super.key});

  @override
  State<RecordingsListScreen> createState() => _RecordingsListScreenState();
}

class _RecordingsListScreenState extends State<RecordingsListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<RecordingsCubit>().fetch();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recordings'),
        actions: [
          IconButton(
            onPressed: () => context.read<RecordingsCubit>().fetch(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<RecordingsCubit, RecordingsState>(
        builder: (context, state) {
          if (state is RecordingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RecordingsFailure) {
            return Center(child: Text(state.message));
          }

          final items = state is RecordingsSuccess ? state.items : const <Recording>[];

          if (items.isEmpty) {
            return Center(
              child: Text(
                'No recordings yet',
                style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final r = items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.preview, arguments: r.url),
                child: Ink(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.play_arrow_rounded, color: theme.colorScheme.onPrimaryContainer, size: 34),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Recording ${r.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(
                                '${Formatters.durationSeconds(r.durationSeconds)} • ${Formatters.bytes(r.sizeBytes)}',
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Formatters.dateTime(r.createdAt),
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}
