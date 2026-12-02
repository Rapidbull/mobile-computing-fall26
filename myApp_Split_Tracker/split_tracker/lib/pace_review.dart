import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pace_pattern.dart';

class PaceReview extends StatefulWidget {
  const PaceReview({
    super.key,
    required this.targetSeconds,
    required this.distanceMeters,
    required this.raceName,
  });
  final double targetSeconds;
  final double distanceMeters;
  final String raceName;

  @override
  State<PaceReview> createState() => _PaceReviewState();
}

class _PaceReviewState extends State<PaceReview> {
  final _form = GlobalKey<FormState>();
  late final _values = List.filled((widget.distanceMeters / 1000).ceil(), '');
  String? _review;
  static const _speech = MethodChannel('split_tracker/pace_speech');

  String _splitLabel(int index) {
    final meters = widget.distanceMeters - index * 1000;
    if (meters >= 1000) return 'Kilometer ${index + 1}';
    final digits = meters == meters.round() ? 0 : 1;
    return 'Final ${meters.toStringAsFixed(digits)} m';
  }

  void _analyze() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final times = _values.map((s) => parseKilometer(s)!).toList();
    final pattern = classifyRace(times, widget.distanceMeters);
    final description = switch (pattern) {
      PacePattern.steady =>
        'Steady. Your kilometer times followed a similar rhythm.',
      PacePattern.quickening =>
        'Getting faster. Your later kilometers generally took less time.',
      PacePattern.slowing =>
        'Slowing down. Your later kilometers generally took more time.',
      PacePattern.uneven =>
        'Uneven. Your pace changed direction across the race thirds.',
    };
    final mean = times.reduce((a, b) => a + b) / (widget.distanceMeters / 1000);
    final gap = (mean - widget.targetSeconds).round();
    final comparison = gap == 0
        ? 'Your average matched your goal pace to the nearest second.'
        : 'On average you were ${gap.abs()} seconds per kilometer '
              '${gap > 0 ? "slower" : "faster"} than goal pace.';
    setState(() => _review = '$description $comparison');
  }

  Future<void> _speak() async {
    try {
      await _speech.invokeMethod<void>('speak', _review);
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech is unavailable on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pacing review')),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter each split time for your ${widget.raceName}, in minutes and seconds.',
            ),
            for (var i = 0; i < _values.length; i++)
              TextFormField(
                decoration: InputDecoration(
                  labelText: _splitLabel(i),
                  hintText: '5:30',
                ),
                keyboardType: TextInputType.text,
                onChanged: (value) {
                  _values[i] = value;
                  if (_review != null) setState(() => _review = null);
                },
                validator: (value) => parseKilometer(value ?? '') == null
                    ? 'Enter a positive time in m:ss, such as 5:30.'
                    : null,
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _analyze,
              child: const Text('Analyze pacing'),
            ),
            if (_review != null) ...[
              const SizedBox(height: 16),
              Text(
                'On-device AI estimate',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Semantics(liveRegion: true, child: Text(_review!)),
              if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                TextButton.icon(
                  onPressed: _speak,
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Read review aloud'),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}
