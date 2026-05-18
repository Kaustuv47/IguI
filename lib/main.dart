import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:convert';
import 'frontend/renderer/rendered_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String? _filePath;
  String? _fileName;
  bool _isLoading = false;
  bool _isJsonValid = false;
  String? _jsonError;

  late final AnimationController _cardController;
  late final Animation<double> _cardOpacity;
  late final Animation<Offset> _cardSlide;

  late final AnimationController _reloadController;
  late final Animation<double> _reloadGlow;

  late final AnimationController _dropOverlayController;
  late final Animation<double> _dropOverlayOpacity;

  bool _isDraggingOver = false;

  static const _dropChannel = MethodChannel('igui/file_drop');

  @override
  void initState() {
    super.initState();

    _cardController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _cardOpacity = CurvedAnimation(parent: _cardController, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic));

    _reloadController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _reloadGlow = CurvedAnimation(parent: _reloadController, curve: Curves.easeOut);

    _dropOverlayController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _dropOverlayOpacity = CurvedAnimation(parent: _dropOverlayController, curve: Curves.easeOut);

    _dropChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'draggingEntered':
          setState(() => _isDraggingOver = true);
          _dropOverlayController.forward();
        case 'draggingExited':
          setState(() => _isDraggingOver = false);
          _dropOverlayController.reverse();
        case 'fileDropped':
          final path = call.arguments as String;
          await _onFileSelected(path);
      }
    });
  }

  @override
  void dispose() {
    _cardController.dispose();
    _reloadController.dispose();
    _dropOverlayController.dispose();
    super.dispose();
  }

  Future<void> _onFileSelected(String path) async {
    _cardController.reset();
    _reloadController.reset();

    final (isValid, error) = _validateJson(path);

    setState(() {
      _filePath = path;
      _fileName = path.split('/').last;
      _isJsonValid = isValid;
      _jsonError = error;
    });

    await _cardController.forward();
    if (isValid) await _reloadController.forward();
  }

  (bool, String?) _validateJson(String path) {
    final file = File(path);
    if (!file.existsSync()) return (false, 'File does not exist.');

    final String content;
    try {
      content = file.readAsStringSync();
    } catch (e) {
      return (false, 'Cannot read file: $e');
    }

    if (content.trim().isEmpty) {
      return (false, 'File is empty. Minimum valid JSON is {}');
    }

    try {
      final decoded = jsonDecode(content);
      if (decoded == null) return (false, 'JSON decoded to null.');
      return (true, null);
    } on FormatException catch (e) {
      final msg = e.message;
      final offset = e.offset;
      if (offset != null) {
        final line = '\n· Near offset $offset: "${_snippet(content, offset)}"';
        return (false, 'Invalid JSON — $msg$line');
      }
      return (false, 'Invalid JSON — $msg');
    } catch (e) {
      return (false, 'Unexpected error: $e');
    }
  }

  String _snippet(String src, int offset) {
    final start = (offset - 10).clamp(0, src.length);
    final end = (offset + 10).clamp(0, src.length);
    return src.substring(start, end).replaceAll('\n', '↵');
  }

  Future<void> _openFile() async {
    final result = await Process.run('osascript', [
      '-e',
      'POSIX path of (choose file with prompt "Select a JSON file" of type {"public.json", "json"})',
    ]);
    if (result.exitCode != 0) return;
    final path = (result.stdout as String).trim();
    if (path.isEmpty) return;
    await _onFileSelected(path);
  }

  Future<void> _reload() async {
    if (_filePath == null || !_isJsonValid || _isLoading) return;
    setState(() => _isLoading = true);

    try {
      final content = await File(_filePath!).readAsString();
      final data = jsonDecode(content);
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: RenderedScreen(data: data is Map ? Map<String, dynamic>.from(data) : {}),
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool get _fileSelected => _filePath != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A14),
      body: Stack(
        children: [
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OpenButton(onTap: _openFile),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeInOutCubic,
                    child: _fileSelected
                        ? Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: SlideTransition(
                              position: _cardSlide,
                              child: FadeTransition(
                                opacity: _cardOpacity,
                                child: _FileInfoSection(
                                  fileName: _fileName!,
                                  filePath: _filePath!,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  // JSON validation error
                  AnimatedSize(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOutCubic,
                    child: (_fileSelected && !_isJsonValid && _jsonError != null)
                        ? Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              builder: (context, v, child) => Opacity(
                                opacity: v,
                                child: Transform.translate(
                                  offset: Offset(0, 8 * (1 - v)),
                                  child: child,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A0A0A),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.redAccent.withOpacity(0.5), width: 1.2),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 1),
                                      child: Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _jsonError!,
                                        style: const TextStyle(
                                          color: Color(0xFFFF7070),
                                          fontSize: 12,
                                          height: 1.5,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 20),

                  AnimatedBuilder(
                    animation: _reloadGlow,
                    builder: (context, _) {
                      return _ReloadButton(
                        active: _fileSelected && _isJsonValid,
                        isLoading: _isLoading,
                        glowProgress: _reloadGlow.value,
                        onTap: _reload,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Drop overlay
          FadeTransition(
            opacity: _dropOverlayOpacity,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.08),
                  border: Border.all(
                    color: const Color(0xFF6C63FF).withOpacity(0.6),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.file_download_outlined,
                          color: Color(0xFF6C63FF),
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Drop JSON file here',
                        style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenButton extends StatefulWidget {
  final VoidCallback onTap;
  const _OpenButton({required this.onTap});

  @override
  State<_OpenButton> createState() => _OpenButtonState();
}

class _OpenButtonState extends State<_OpenButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [const Color(0xFF8B82FF), const Color(0xFFB07FD6)]
                  : [const Color(0xFF6C63FF), const Color(0xFF9B59B6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(_hovered ? 0.55 : 0.35),
                blurRadius: _hovered ? 28 : 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'Open',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FileInfoSection extends StatelessWidget {
  final String fileName;
  final String filePath;

  const _FileInfoSection({required this.fileName, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filename card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF14142A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.45), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.08),
                blurRadius: 16,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insert_drive_file_outlined,
                  color: Color(0xFF6C63FF),
                  size: 17,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FILE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6C63FF),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fileName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Path card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF252540), width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF252540),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.folder_outlined,
                  color: Color(0xFF7070A0),
                  size: 17,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PATH',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7070A0),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      filePath,
                      style: const TextStyle(
                        color: Color(0xFF9090B8),
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        height: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReloadButton extends StatefulWidget {
  final bool active;
  final bool isLoading;
  final double glowProgress;
  final VoidCallback onTap;

  const _ReloadButton({
    required this.active,
    required this.isLoading,
    required this.glowProgress,
    required this.onTap,
  });

  @override
  State<_ReloadButton> createState() => _ReloadButtonState();
}

class _ReloadButtonState extends State<_ReloadButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final canTap = widget.active && !widget.isLoading;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: canTap ? widget.onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 52,
          decoration: BoxDecoration(
            color: widget.active
                ? (_hovered ? const Color(0xFF1E1E38) : const Color(0xFF161628))
                : const Color(0xFF0E0E1A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.active
                  ? Color.lerp(
                      const Color(0xFF2A2A4A),
                      const Color(0xFF6C63FF),
                      widget.glowProgress,
                    )!
                  : const Color(0xFF1E1E2E),
              width: 1.4,
            ),
            boxShadow: widget.active && _hovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Color(0xFF6C63FF),
                      strokeWidth: 2,
                    ),
                  )
                : AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: TextStyle(
                      color: widget.active
                          ? Color.lerp(
                              const Color(0xFF3A3A5A),
                              const Color(0xFF6C63FF),
                              widget.glowProgress,
                            )!
                          : const Color(0xFF2E2E45),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                    child: const Text('Reload'),
                  ),
          ),
        ),
      ),
    );
  }
}

