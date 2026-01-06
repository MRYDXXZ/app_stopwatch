import 'dart:async';

import 'package:flutter/material.dart';

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  final List<Duration> _laps = [];

  static const Duration _updateInterval = Duration(milliseconds: 30);

  void _start() {
    if (!_stopwatch.isRunning) {
      _stopwatch.start();
      _ticker = Timer.periodic(_updateInterval, (_) => setState(() {}));
    }
  }

  void _stop() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _ticker?.cancel();
      _ticker = null;
      setState(() {});
    }
  }

  void _reset() {
    _stopwatch.reset();
    _laps.clear();
    setState(() {});
  }

  void _lap() {
    if (_stopwatch.isRunning) {
      _laps.insert(0, _stopwatch.elapsed);
      setState(() {});
    }
  }

  String _formattedTime(Duration d) {
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds = (d.inMilliseconds % 1000).toString().padLeft(3, '0');
    return "$minutes:$seconds.$milliseconds"; // mm:ss.SSS
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _stopwatch.elapsed;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1724),
      appBar: AppBar(
        title: const Text('Stopwatch'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AspectRatio(
                aspectRatio: 3.5,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF081227), Color(0xFF11203A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.6),
                        offset: const Offset(0, 6),
                        blurRadius: 10,
                      ),
                    ],
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formattedTime(elapsed),
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 48,
                            letterSpacing: 1.2,
                            color: Color(0xFFE6F2FF),
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(
                                color: Colors.black45,
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: _stopwatch.isRunning ? 0.0 : 0.7,
                          child: const Text(
                            'Classic · Modern · Unique',
                            style: TextStyle(
                              color: Color(0xFF92A6BF),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _stopwatch.isRunning ? _lap : null,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.grey.shade800,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text('Lap'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_stopwatch.isRunning) {
                          _stop();
                        } else {
                          _start();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor:
                            _stopwatch.isRunning ? Colors.redAccent : Colors.teal,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: child,
                        ),
                        child: Text(
                          _stopwatch.isRunning ? 'Stop' : 'Start',
                          key: ValueKey<bool>(_stopwatch.isRunning),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _stop();
                        _reset();
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Laps
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF07101A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _laps.isEmpty
                    ? const Center(
                        child: Text(
                          'No laps yet — press Start then Lap',
                          style: TextStyle(color: Color(0xFF7C98B2)),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _laps.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final lap = _laps[index];
                          final previous =
                              index + 1 < _laps.length ? _laps[index + 1] : Duration.zero;
                          final diff = lap - previous;
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal,
                              child: Text('${_laps.length - index}'),
                            ),
                            title: Text(
                              _formattedTime(lap),
                              style: const TextStyle(color: Color(0xFFE6F2FF)),
                            ),
                            subtitle: Text(
                              '+ ${_formattedTime(diff)}',
                              style: const TextStyle(color: Color(0xFF7C98B2)),
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
