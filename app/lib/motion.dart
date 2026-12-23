part of 'main.dart';

// How-to motion clips (animation_video.md section 5).
// Bundled, offline, display-only: a clip never starts or completes a step
// or a timer. Instruction text stays on screen as the caption.

/// One bundled clip. [loop] clips start and end on near-identical frames.
class MotionClip {
  const MotionClip(this.name, {this.loop = false});
  final String name;
  final bool loop;
  String get asset => 'assets/motion/$name.mp4';
  String get poster => 'assets/motion/posters/$name.jpg';
}

/// Every finished clip bundled in assets/motion/ (19 of 63 planned).
/// toner_pour is deliberately absent: its draft has a third-hand flaw and
/// is waiting on a retake. Add new clips here as batches finish.
const motionCatalog = <MotionClip>[
  MotionClip('hands_wash'),
  MotionClip('wet_face'),
  MotionClip('cleanser_palm'),
  MotionClip('massage_forehead', loop: true),
  MotionClip('massage_nose', loop: true),
  MotionClip('massage_cheeks', loop: true),
  MotionClip('massage_jaw', loop: true),
  MotionClip('rinse_foam'),
  MotionClip('pat_dry'),
  MotionClip('hands_dry'),
  MotionClip('remover_pad'),
  MotionClip('pad_eye'),
  MotionClip('pad_wipe'),
  MotionClip('pad_all'),
  MotionClip('water_smooth'),
  MotionClip('shave_cream'),
  MotionClip('shave_strokes'),
  MotionClip('razor_rinse'),
  MotionClip('toner_press'),
];

MotionClip _clip(String name) =>
    motionCatalog.firstWhere((c) => c.name == name);

List<MotionClip> _seq(List<String> names) => [for (final n in names) _clip(n)];

/// Clip sequence for a routine step, in play order. Empty when no finished
/// clip covers the step yet (the step simply shows no video).
List<MotionClip> motionClipsForStep(CareStep step) {
  final text = '${step.type} ${step.title} ${step.product} ${step.tag}'
      .toLowerCase();
  bool has(List<String> words) => words.any(text.contains);
  if (has(['shave', 'razor'])) {
    return _seq(['shave_cream', 'shave_strokes', 'razor_rinse']);
  }
  if (has([
        'makeup removal',
        'makeup remover',
        'micellar',
        'sunscreen removal',
      ]) ||
      RegExp(r'\b(?:remove|take off) (?:your )?(?:eye )?makeup\b')
          .hasMatch(text)) {
    return _seq(['hands_dry', 'remover_pad', 'pad_eye', 'pad_wipe', 'pad_all']);
  }
  if (has(['wash hands', 'wash your hands', 'hand wash'])) {
    return _seq(['hands_wash']);
  }
  if (has(['dry hands', 'dry your hands'])) return _seq(['hands_dry']);
  if (has(['toner', 'essence'])) return _seq(['toner_press']);
  if (has(['water rinse', 'rinse with water', 'splash'])) {
    return _seq(['hands_wash', 'wet_face', 'water_smooth', 'pat_dry']);
  }
  if (has(['cleanser', 'cleanse', 'face wash', 'facial wash', 'rinse foam']) ||
      const {'wash', 'foam'}.contains(step.title.trim().toLowerCase())) {
    return _seq([
      'hands_wash',
      'wet_face',
      'cleanser_palm',
      'massage_forehead',
      'massage_nose',
      'massage_cheeks',
      'massage_jaw',
      'rinse_foam',
      'pat_dry',
    ]);
  }
  return const [];
}

/// Test seam: when true, no platform player is created, so widget tests can
/// pumpAndSettle. Production code never sets this.
bool motionUseFakePlayer = false;

class HowToMotion extends StatefulWidget {
  const HowToMotion({super.key, required this.step});
  final CareStep step;
  @override
  State<HowToMotion> createState() => _HowToMotionState();
}

class _HowToMotionState extends State<HowToMotion> with WidgetsBindingObserver {
  late List<MotionClip> clips;
  VideoPlayerController? _controller;
  int _index = 0;
  bool _muted = false;
  bool _finished = false;
  bool _failed = false;
  bool _resumePlayback = false;

  bool get _appIsActive => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.resumed || null => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    clips = motionClipsForStep(widget.step);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduce) {
      _disposeController();
    } else if (clips.isNotEmpty &&
        !motionUseFakePlayer &&
        _controller == null &&
        !_finished &&
        !_failed) {
      _load(_index);
    }
  }

  @override
  void didUpdateWidget(HowToMotion old) {
    super.didUpdateWidget(old);
    if (old.step.id != widget.step.id) {
      clips = motionClipsForStep(widget.step);
      _index = 0;
      _finished = false;
      _failed = false;
      _disposeController();
      if (clips.isNotEmpty && !context.motion.reduce && !motionUseFakePlayer) {
        _load(0);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      if (_resumePlayback && !_finished) c.play();
      _resumePlayback = false;
    } else if (c.value.isPlaying) {
      _resumePlayback = true;
      c.pause();
    }
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    _resumePlayback = false;
    if (controller == null) return;
    controller.removeListener(_onTick);
    if (controller.value.isPlaying) controller.pause();
    controller.dispose();
  }

  Future<void> _load(int index) async {
    _disposeController();
    final clip = clips[index];
    final controller = VideoPlayerController.asset(
      clip.asset,
      // This widget pauses playback and handles foreground transitions.
      videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: true),
    );
    _controller = controller;
    controller.addListener(_onTick);
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      await controller.setLooping(clip.loop && clips.length == 1);
      if (!mounted || _controller != controller) return;
      await controller.setVolume(_muted ? 0 : 1);
      if (!mounted || _controller != controller) return;
      if (_appIsActive) {
        await controller.play();
      } else {
        _resumePlayback = true;
      }
      if (mounted && _controller == controller) setState(() {});
    } catch (_) {
      // Missing/corrupt asset or no platform player (tests): poster fallback.
      if (mounted && _controller == controller) {
        setState(() => _failed = true);
      }
    }
  }

  void _onTick() {
    final c = _controller;
    if (c == null || !mounted || !c.value.isInitialized) return;
    final v = c.value;
    final done = v.duration > Duration.zero && v.position >= v.duration;
    if (!done || v.isPlaying) return;
    if (_index < clips.length - 1) {
      _index++;
      _load(_index);
    } else if (!_finished) {
      // Hold the last frame until the user moves on.
      setState(() => _finished = true);
    }
  }

  void _replay() {
    setState(() {
      _index = 0;
      _finished = false;
    });
    _load(0);
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    _controller?.setVolume(_muted ? 0 : 1);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    if (clips.isEmpty) return const SizedBox.shrink();
    final reduce = c.motion.reduce;
    final controller = _controller;
    final showVideo =
        !reduce &&
        !motionUseFakePlayer &&
        !_failed &&
        controller != null &&
        controller.value.isInitialized;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
            color: const Color(0xFFE8EFE9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (showVideo)
                        VideoPlayer(controller)
                      else
                        Image.asset(
                          clips[_index].poster,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const ColoredBox(color: Color(0xFFE8EFE9)),
                        ),
                      if (!reduce && !motionUseFakePlayer)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: IconButton.filledTonal(
                            tooltip: _muted ? 'Unmute' : 'Mute',
                            onPressed: _toggleMute,
                            icon: Icon(
                              _muted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                            ),
                          ),
                        ),
                      if (_finished && !reduce && !motionUseFakePlayer)
                        Center(
                          child: IconButton.filledTonal(
                            tooltip: 'Replay',
                            onPressed: _replay,
                            icon: const Icon(Icons.replay_rounded),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: Text(
                    widget.step.title,
                    textAlign: TextAlign.center,
                    style: c.type[TypeRole.body],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
