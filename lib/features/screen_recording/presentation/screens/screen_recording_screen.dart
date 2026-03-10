import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/utils/permissions_service.dart';
import '../../../upload_recording/presentation/cubit/upload_recording_cubit.dart';
import '../../../upload_recording/presentation/cubit/upload_recording_state.dart';
import '../cubit/screen_recording_cubit.dart';
import '../cubit/screen_recording_state.dart';

class ScreenRecordingScreen extends StatefulWidget {
  const ScreenRecordingScreen({super.key});

  @override
  State<ScreenRecordingScreen> createState() => _ScreenRecordingScreenState();
}

class _ScreenRecordingScreenState extends State<ScreenRecordingScreen> {
  Timer? _timer;
  int _seconds = 0;

  final String _matchLabel = 'Match 1';
  final String _teamA = 'Team A';
  final String _teamB = 'Team B';

  int _runs = 0;
  int _wickets = 0;
  int _legalBalls = 0;

  final _permissions = PermissionsService();

  String _format(int seconds) {
    final d = Duration(seconds: seconds);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  String _oversText() {
    final overs = _legalBalls ~/ 6;
    final balls = _legalBalls % 6;
    return '$overs.$balls';
  }

  void _addRuns(int runs) {
    setState(() {
      _runs += runs;
      _legalBalls += 1;
    });
  }

  void _addExtra({required int runs, required bool legalBall}) {
    setState(() {
      _runs += runs;
      if (legalBall) _legalBalls += 1;
    });
  }

  void _addWicket() {
    setState(() {
      if (_wickets < 10) _wickets += 1;
      _legalBalls += 1;
    });
  }

  void _resetScore() {
    setState(() {
      _runs = 0;
      _wickets = 0;
      _legalBalls = 0;
    });
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Screen Recording')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final overlayHeight = constraints.maxHeight * 0.25;

            return Column(
              children: [
                SizedBox(
                  height: overlayHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _matchLabel,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                'Overs ${_oversText()}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$_teamA vs $_teamB',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$_runs/$_wickets',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 12),
                              BlocBuilder<
                                ScreenRecordingCubit,
                                ScreenRecordingState
                              >(
                                builder: (context, state) {
                                  final isRec = context
                                      .read<ScreenRecordingCubit>()
                                      .isRecording;
                                  final isPaused = context
                                      .read<ScreenRecordingCubit>()
                                      .isPaused;
                                  final status = isRec
                                      ? (isPaused ? 'Paused' : 'Recording')
                                      : 'Ready';
                                  return Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: isRec
                                              ? (isPaused
                                                    ? Colors.amber
                                                    : Colors.red)
                                              : theme
                                                    .colorScheme
                                                    .outlineVariant,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        status,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Timer',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _format(_seconds),
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 74,
                              child: FilledButton.tonalIcon(
                                onPressed: _resetScore,
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Reset'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 2.2,
                            children: [
                              _ScoreButton(
                                label: '1',
                                onTap: () => _addRuns(1),
                              ),
                              _ScoreButton(
                                label: '2',
                                onTap: () => _addRuns(2),
                              ),
                              _ScoreButton(
                                label: '3',
                                onTap: () => _addRuns(3),
                              ),
                              _ScoreButton(
                                label: '4',
                                highlight: true,
                                onTap: () => _addRuns(4),
                              ),
                              _ScoreButton(
                                label: '5',
                                onTap: () => _addRuns(5),
                              ),
                              _ScoreButton(
                                label: '6',
                                highlight: true,
                                onTap: () => _addRuns(6),
                              ),
                              _ScoreButton(
                                label: 'Wide',
                                onTap: () =>
                                    _addExtra(runs: 1, legalBall: false),
                              ),
                              _ScoreButton(
                                label: 'No Ball',
                                onTap: () =>
                                    _addExtra(runs: 1, legalBall: false),
                              ),
                              _ScoreButton(
                                label: 'Wicket',
                                danger: true,
                                onTap: _addWicket,
                              ),
                              _ScoreButton(
                                label: 'Leg Byes',
                                onTap: () =>
                                    _addExtra(runs: 1, legalBall: true),
                              ),
                              _ScoreButton(
                                label: 'Byes',
                                onTap: () =>
                                    _addExtra(runs: 1, legalBall: true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        BlocConsumer<
                          ScreenRecordingCubit,
                          ScreenRecordingState
                        >(
                          listener: (context, state) {
                            if (state is ScreenRecordingFailure) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(state.message)),
                              );
                            }
                          },
                          builder: (context, state) {
                            final loading = state is ScreenRecordingLoading;
                            final cubit = context.read<ScreenRecordingCubit>();

                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: loading
                                            ? null
                                            : () async {
                                                final ok = await _permissions
                                                    .ensureRecordingPermissions();
                                                if (!ok) {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Permissions denied',
                                                      ),
                                                    ),
                                                  );
                                                  return;
                                                }

                                                await cubit.start(
                                                  fileName:
                                                      'recording_${DateTime.now().millisecondsSinceEpoch}',
                                                );
                                                _seconds = 0;
                                                _startTimer();
                                                setState(() {});
                                              },
                                        icon: const Icon(
                                          Icons.fiber_manual_record,
                                        ),
                                        label: const Text('Record'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed:
                                            (!cubit.isRecording || loading)
                                            ? null
                                            : () async {
                                                if (cubit.isPaused) {
                                                  await cubit.resume();
                                                } else {
                                                  await cubit.pause();
                                                }
                                                setState(() {});
                                              },
                                        icon: Icon(
                                          cubit.isPaused
                                              ? Icons.play_arrow_rounded
                                              : Icons.pause_rounded,
                                        ),
                                        label: Text(
                                          cubit.isPaused ? 'Resume' : 'Pause',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: FilledButton.tonalIcon(
                                    onPressed: (!cubit.isRecording || loading)
                                        ? null
                                        : () async {
                                            final rec = await cubit.stop();
                                            _stopTimer();
                                            setState(() {});
                                            if (rec != null) {
                                              final file = File(rec.path);
                                              if (!context.mounted) return;
                                              context
                                                  .read<UploadRecordingCubit>()
                                                  .reset();
                                              _showUploadSheet(context, file);
                                            }
                                          },
                                    icon: const Icon(Icons.stop_rounded),
                                    label: const Text('Stop & Save'),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showUploadSheet(BuildContext context, File file) async {
    final theme = Theme.of(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Upload recording',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                file.path,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(
                    this.context,
                  ).pushNamed(AppRoutes.preview, arguments: file.path);
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Preview'),
              ),
              const SizedBox(height: 12),
              BlocBuilder<UploadRecordingCubit, UploadRecordingState>(
                builder: (context, state) {
                  final progress = state is UploadRecordingLoading
                      ? state.progress
                      : 0.0;
                  final uploading = state is UploadRecordingLoading;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LinearProgressIndicator(
                        value: uploading ? progress : null,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: uploading
                            ? null
                            : () => context.read<UploadRecordingCubit>().upload(
                                file,
                              ),
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: const Text('Upload'),
                      ),
                      if (state is UploadRecordingSuccess)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Uploaded successfully',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      if (state is UploadRecordingFailure)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            state.message,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScoreButton extends StatelessWidget {
  const _ScoreButton({
    required this.label,
    required this.onTap,
    this.highlight = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlight;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = danger
        ? theme.colorScheme.errorContainer
        : highlight
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest;
    final fg = danger
        ? theme.colorScheme.onErrorContainer
        : highlight
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
