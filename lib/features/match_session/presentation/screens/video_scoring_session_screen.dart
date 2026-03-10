import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/utils/permissions_service.dart';
import '../../../screen_recording/presentation/cubit/screen_recording_cubit.dart';
import '../../../screen_recording/presentation/cubit/screen_recording_state.dart';
import '../../../upload_recording/presentation/cubit/upload_recording_cubit.dart';
import '../../../upload_recording/presentation/cubit/upload_recording_state.dart';
import '../cubit/match_session_cubit.dart';
import '../cubit/match_session_state.dart';

class VideoScoringSessionScreen extends StatefulWidget {
  const VideoScoringSessionScreen({super.key});

  @override
  State<VideoScoringSessionScreen> createState() =>
      _VideoScoringSessionScreenState();
}

class _ScoringGridScrollable extends StatelessWidget {
  const _ScoringGridScrollable();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: _ScoringGrid(),
      ),
    );
  }
}

class _VideoScoringSessionScreenState extends State<VideoScoringSessionScreen> {
  final _permissions = PermissionsService();

  VideoPlayerController? _video;
  ChewieController? _chewie;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      const dummyUrl =
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
      final controller = VideoPlayerController.networkUrl(Uri.parse(dummyUrl));
      await controller.initialize();

      final chewie = ChewieController(
        videoPlayerController: controller,
        autoPlay: true,
        looping: true,
        showControls: false,
        allowFullScreen: false,
      );

      if (!mounted) {
        await controller.dispose();
        chewie.dispose();
        return;
      }

      setState(() {
        _video = controller;
        _chewie = chewie;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Session'), actions: const []),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final videoHeight = constraints.maxHeight * 0.25;
            return Column(
              children: [
                SizedBox(
                  height: videoHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_error != null)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          else if (_chewie == null)
                            const Center(child: CircularProgressIndicator())
                          else
                            Chewie(controller: _chewie!),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                10,
                                10,
                                56,
                              ),
                              child: _ScoreboardOverlay(),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: _VideoControlBar(
                                controller: _video,
                                onFullscreen: _video == null
                                    ? null
                                    : () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                _FullscreenVideoWithScore(
                                                  controller: _video!,
                                                ),
                                          ),
                                        );
                                      },
                              ),
                            ),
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
                        Card(
                          elevation: 0,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const Icon(Icons.sports_cricket),
                                const SizedBox(width: 10),
                                Expanded(
                                  child:
                                      BlocBuilder<
                                        MatchSessionCubit,
                                        MatchSessionState
                                      >(
                                        builder: (context, s) {
                                          return Text(
                                            '${s.teamA} vs ${s.teamB} • Ov ${s.oversText}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          );
                                        },
                                      ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _showScoringControls(context),
                                  icon: const Icon(Icons.tune),
                                  label: const Text('Edit'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Card(
                            elevation: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Scoring',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const Spacer(),
                                      FilledButton.tonalIcon(
                                        onPressed: () => context
                                            .read<MatchSessionCubit>()
                                            .resetScore(),
                                        icon: const Icon(Icons.restart_alt),
                                        label: const Text('Reset'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Expanded(
                                    child: _ScoringGridScrollable(),
                                  ),
                                ],
                              ),
                            ),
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
                            final recCubit = context
                                .read<ScreenRecordingCubit>();
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed:
                                            (loading || recCubit.isRecording)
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
                                                await recCubit.start(
                                                  fileName:
                                                      'session_${DateTime.now().millisecondsSinceEpoch}',
                                                );
                                              },
                                        icon: Icon(
                                          recCubit.isRecording
                                              ? Icons.check_circle_outline
                                              : Icons.fiber_manual_record,
                                        ),
                                        label: Text(
                                          recCubit.isRecording
                                              ? 'Recording'
                                              : 'Record',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed:
                                            (!recCubit.isRecording || loading)
                                            ? null
                                            : () async {
                                                if (recCubit.isPaused) {
                                                  await recCubit.resume();
                                                } else {
                                                  await recCubit.pause();
                                                }
                                                setState(() {});
                                              },
                                        icon: Icon(
                                          recCubit.isPaused
                                              ? Icons.play_arrow_rounded
                                              : Icons.pause_rounded,
                                        ),
                                        label: Text(
                                          recCubit.isPaused
                                              ? 'Resume'
                                              : 'Pause',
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
                                    onPressed:
                                        (!recCubit.isRecording || loading)
                                        ? null
                                        : () async {
                                            final rec = await recCubit.stop();
                                            if (rec != null) {
                                              final file = File(rec.path);
                                              if (!context.mounted) return;
                                              context
                                                  .read<UploadRecordingCubit>()
                                                  .reset();
                                              await _showUploadSheet(
                                                context,
                                                file,
                                              );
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

  Future<void> _showScoringControls(BuildContext context) async {
    final theme = Theme.of(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Scoring',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const _ScoringGrid(),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => context.read<MatchSessionCubit>().resetScore(),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset score'),
              ),
            ],
          ),
        );
      },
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

class _ScoreboardOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final base = theme.textTheme.bodySmall?.copyWith(color: Colors.white70);
    final strong = theme.textTheme.bodySmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w900,
    );
    final strip = const Color(0xFF0B1B3A);
    final stripAccent = const Color(0xFF1D4ED8);

    return BlocBuilder<MatchSessionCubit, MatchSessionState>(
      builder: (context, s) {
        return Container(
          width: double.infinity,
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: strip.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 108,
                height: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      stripAccent.withValues(alpha: 0.95),
                      stripAccent.withValues(alpha: 0.55),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${s.runs}/${s.wickets}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${s.teamA} vs ${s.teamB}  ',
                        style: strong,
                      ),
                      TextSpan(text: '•  ', style: base),
                      TextSpan(text: 'Ov ${s.oversText}  ', style: strong),
                      TextSpan(text: '•  ', style: base),
                      TextSpan(text: '${s.striker}  ', style: strong),
                      TextSpan(text: '& ', style: base),
                      TextSpan(text: '${s.nonStriker}  ', style: strong),
                      TextSpan(text: '•  Bowl ', style: base),
                      TextSpan(text: s.bowler, style: strong),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  s.lastEvent,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VideoControlBar extends StatelessWidget {
  const _VideoControlBar({
    required this.controller,
    required this.onFullscreen,
  });

  final VideoPlayerController? controller;
  final VoidCallback? onFullscreen;

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          if (c == null)
            const SizedBox(width: 40)
          else
            ValueListenableBuilder(
              valueListenable: c,
              builder: (context, value, _) {
                final playing = value.isPlaying;
                return IconButton(
                  onPressed: () {
                    if (playing) {
                      c.pause();
                    } else {
                      c.play();
                    }
                  },
                  icon: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                  tooltip: playing ? 'Pause' : 'Play',
                );
              },
            ),
          const Spacer(),
          IconButton(
            onPressed: onFullscreen,
            icon: const Icon(Icons.fullscreen_rounded, color: Colors.white),
            tooltip: 'Fullscreen',
          ),
        ],
      ),
    );
  }
}

class _FullscreenVideoWithScore extends StatelessWidget {
  const _FullscreenVideoWithScore({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio == 0
                    ? 16 / 9
                    : controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 72),
                child: _ScoreboardOverlay(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: _VideoControlBar(
                  controller: controller,
                  onFullscreen: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoringGrid extends StatelessWidget {
  const _ScoringGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: [
        _ScoreButton(
          label: '1',
          onTap: () => context.read<MatchSessionCubit>().addRuns(1),
        ),
        _ScoreButton(
          label: '2',
          onTap: () => context.read<MatchSessionCubit>().addRuns(2),
        ),
        _ScoreButton(
          label: '3',
          onTap: () => context.read<MatchSessionCubit>().addRuns(3),
        ),
        _ScoreButton(
          label: '4',
          highlight: true,
          onTap: () => context.read<MatchSessionCubit>().addRuns(4),
        ),
        _ScoreButton(
          label: '5',
          onTap: () => context.read<MatchSessionCubit>().addRuns(5),
        ),
        _ScoreButton(
          label: '6',
          highlight: true,
          onTap: () => context.read<MatchSessionCubit>().addRuns(6),
        ),
        _ScoreButton(
          label: 'Wide',
          onTap: () => context.read<MatchSessionCubit>().wide(),
        ),
        _ScoreButton(
          label: 'No Ball',
          onTap: () => context.read<MatchSessionCubit>().noBall(),
        ),
        _ScoreButton(
          label: 'Leg Byes',
          onTap: () => context.read<MatchSessionCubit>().legByes(),
        ),
        _ScoreButton(
          label: 'Byes',
          onTap: () => context.read<MatchSessionCubit>().byes(),
        ),
        _ScoreButton(
          label: 'Wicket',
          danger: true,
          onTap: () => context.read<MatchSessionCubit>().wicket(),
        ),
      ],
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
