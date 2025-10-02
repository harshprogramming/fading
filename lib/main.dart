import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Color _textColor = Colors.deepPurple;

  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _pickColor(BuildContext context) async {
    final colors = <Color>[
      Colors.black,
      Colors.white,
      Colors.red,
      Colors.pink,
      Colors.deepPurple,
      Colors.blue,
      Colors.teal,
      Colors.green,
      Colors.orange,
      Colors.brown,
      Colors.grey,
      Colors.cyan,
    ];
    final result = await showDialog<Color>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Pick text color'),
          content: SizedBox(
            width: 320,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in colors)
                  InkWell(
                    onTap: () => Navigator.of(ctx).pop(c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          width: 2,
                          color: Theme.of(ctx)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            )
          ],
        );
      },
    );
    if (result != null) {
      setState(() => _textColor = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fading Text Animation',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: _HomePager(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
        currentTextColor: _textColor,
        onPickColor: _pickColor,
      ),
    );
  }
}

class _HomePager extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final Color currentTextColor;
  final Future<void> Function(BuildContext) onPickColor;

  const _HomePager({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    required this.currentTextColor,
    required this.onPickColor,
  });

  @override
  State<_HomePager> createState() => _HomePagerState();
}

class _HomePagerState extends State<_HomePager> {
  final _controller = PageController();

  IconData get _themeIcon =>
      widget.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fading Text Animation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: () => widget.onPickColor(context),
          ),
          IconButton(
            icon: Icon(_themeIcon),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: PageView(
        controller: _controller,
        children: [
          FadingTextScreen(
            title: "Ease In/Out (1s)",
            textColor: widget.currentTextColor,
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
          ),
          FadingTextScreen(
            title: "Cubic (2.5s)",
            textColor: widget.currentTextColor,
            duration: const Duration(milliseconds: 2500),
            curve: Curves.easeInOutCubic,
          ),
        ],
      ),
    );
  }
}

class FadingTextScreen extends StatefulWidget {
  final String title;
  final Color textColor;
  final Duration duration;
  final Curve curve;

  const FadingTextScreen({
    super.key,
    required this.title,
    required this.textColor,
    required this.duration,
    required this.curve,
  });

  @override
  State<FadingTextScreen> createState() => _FadingTextScreenState();
}

class _FadingTextScreenState extends State<FadingTextScreen> {
  bool _visible = true;
  bool _showFrame = true;

  void _toggleVisibility() => setState(() => _visible = !_visible);

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(fontSize: 28, color: widget.textColor);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _toggleVisibility,
              child: Center(
                child: AnimatedOpacity(
                  opacity: _visible ? 1.0 : 0.0,
                  duration: widget.duration,
                  curve: widget.curve,
                  child: Text('Hello, Flutter!', style: textStyle),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Show Frame'),
              value: _showFrame,
              onChanged: (v) => setState(() => _showFrame = v),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: _showFrame
                      ? Border.all(width: 3, color: onSurface)
                      : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: Image.network(
                      'https://picsum.photos/400',
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, event) {
                        if (event == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stack) =>
                      const Center(child: Icon(Icons.broken_image, size: 56)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
            Center(
              child: ElevatedButton(
                onPressed: _toggleVisibility,
                child: const Icon(Icons.play_arrow),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleVisibility,
        label: const Text('Opacity'),
      ),
    );
  }
}
