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
  final title = step.title.toLowerCase();
  bool word(String w) => RegExp('\\b$w\\b').hasMatch(title);
  if (word('shave') || word('razor')) {
    return _seq(['shave_cream', 'shave_strokes', 'razor_rinse']);
  }
  if ((word('makeup') &&
          (title.contains('remove') || title.contains('removal'))) ||
      word('micellar') ||
      title.contains('remover')) {
    return _seq(['hands_dry', 'remover_pad', 'pad_eye', 'pad_wipe', 'pad_all']);
  }
  if (word('toner') || word('essence')) return _seq(['toner_press']);
  if (title.contains('wash hands') || title.contains('wash your hands')) {
    return _seq(['hands_wash']);
  }
  if (title.contains('dry hands') || title.contains('dry your hands')) {
    return _seq(['hands_dry']);
  }
  if (title.contains('water rinse') ||
      title.contains('rinse with water') ||
      word('splash')) {
    return _seq(['hands_wash', 'wet_face', 'water_smooth', 'pat_dry']);
  }
  if (step.type == 'Cleanser' || step.type == 'Cleanse') {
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
  bool _wasPlaying = false;
  bool _userPaused = false;
  int _plays = 0;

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
      _controller?.pause();
      _disposeController();
    } else if (clips.isNotEmpty &&
        !motionUseFakePlayer &&
        _controller == null &&
        !_failed) {
      _load(_index);
    }
  }

  @override
  void didUpdateWidget(HowToMotion old) {
    super.didUpdateWidget(old);
    if (old.step.id != widget.step.id ||
        old.step.type != widget.step.type ||
        old.step.title != widget.step.title) {
      clips = motionClipsForStep(widget.step);
      _index = 0;
      _finished = false;
      _failed = false;
      _userPaused = false;
      _plays = 0;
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
      if (_wasPlaying && !_finished && !_userPaused) c.play();
      _wasPlaying = false;
    } else if (c.value.isPlaying) {
      _wasPlaying = true;
      c.pause();
    }
  }

  void _disposeController() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    _controller = null;
  }

  Future<void> _load(int index) async {
    _disposeController();
    final clip = clips[index];
    final controller = VideoPlayerController.asset(clip.asset);
    _controller = controller;
    controller.addListener(_onTick);
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      await controller.setLooping(clip.loop && clips.length == 1);
      await controller.setVolume(_muted ? 0 : 1);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      // Missing/corrupt asset or no platform player (tests): skip this clip,
      // poster fallback only when nothing can play.
      if (!mounted || _controller != controller) return;
      if (_index < clips.length - 1) {
        _index++;
        _plays = 0;
        _load(_index);
      } else {
        setState(() => _failed = true);
      }
    }
  }

  void _onTick() {
    final c = _controller;
    if (c == null || !mounted || !c.value.isInitialized) return;
    final v = c.value;
    final done = v.duration > Duration.zero && v.position >= v.duration;
    if (!done || v.isPlaying || _userPaused) return;
    if (clips[_index].loop && _plays < 1) {
      _plays++;
      c.seekTo(Duration.zero);
      c.play();
    } else if (_index < clips.length - 1) {
      _index++;
      _plays = 0;
      _load(_index);
    } else if (!_finished) {
      // Hold the last frame until the user moves on.
      setState(() => _finished = true);
    }
  }

  void _replay() {
    setState(() {
      _index = 0;
      _plays = 0;
      _finished = false;
      _failed = false;
      _userPaused = false;
    });
    _load(0);
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    setState(() => _userPaused = !_userPaused);
    if (_userPaused) {
      c.pause();
    } else {
      c.play();
    }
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
                      if (!reduce && !motionUseFakePlayer && !_failed)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton.filledTonal(
                                tooltip: _userPaused ? 'Play' : 'Pause',
                                onPressed: _togglePlay,
                                icon: Icon(
                                  _userPaused
                                      ? Icons.play_arrow_rounded
                                      : Icons.pause_rounded,
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip: _muted ? 'Unmute' : 'Mute',
                                onPressed: _toggleMute,
                                icon: Icon(
                                  _muted
                                      ? Icons.volume_off_rounded
                                      : Icons.volume_up_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if ((_finished || _failed) &&
                          !reduce &&
                          !motionUseFakePlayer)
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
                  child: ExcludeSemantics(
                    child: Text(
                      widget.step.title,
                      textAlign: TextAlign.center,
                      // Card is always pale sage, so caption ink is fixed
                      // dark in both themes.
                      style: c.type[TypeRole.body].copyWith(
                        color: const Color(0xFF17251E),
                      ),
                    ),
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
