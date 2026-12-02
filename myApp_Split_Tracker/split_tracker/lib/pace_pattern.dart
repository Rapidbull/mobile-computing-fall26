enum PacePattern { steady, quickening, slowing, uneven }

// Examples describe pace changes between the first, middle and final thirds.
const examples = <(double, double, PacePattern)>[
  (0, 0, PacePattern.steady),
  (-0.05, -0.05, PacePattern.quickening),
  (-0.10, 0, PacePattern.quickening),
  (0, -0.10, PacePattern.quickening),
  (0.05, 0.05, PacePattern.slowing),
  (0.10, 0, PacePattern.slowing),
  (0, 0.10, PacePattern.slowing),
  (0.06, -0.06, PacePattern.uneven),
  (-0.06, 0.06, PacePattern.uneven),
];

// Distribute each entered split across the race thirds it overlaps. A short
// finish segment contributes only its actual time and distance.
PacePattern classifyRace(List<int> seconds, double distanceMeters) {
  final third = distanceMeters / 3;
  final totals = [0.0, 0.0, 0.0];
  for (var i = 0; i < seconds.length; i++) {
    final start = i * 1000.0;
    final end = (start + 1000).clamp(start, distanceMeters);
    for (var part = 0; part < 3; part++) {
      final left = (part * third).clamp(start, end);
      final right = ((part + 1) * third).clamp(start, end);
      totals[part] += seconds[i] * (right - left) / (end - start);
    }
  }
  return classifySplits(totals[0], totals[1], totals[2]);
}

PacePattern classifySplits(double first, double middle, double last) {
  final mean = (first + middle + last) / 3;
  final x = (middle - first) / mean;
  final y = (last - middle) / mean;
  var nearest = PacePattern.steady;
  var shortest = double.infinity;
  for (final (a, b, label) in examples) {
    final distance = (x - a) * (x - a) + (y - b) * (y - b);
    if (distance < shortest) {
      shortest = distance;
      nearest = label;
    }
  }
  return nearest;
}

int? parseKilometer(String input) {
  final parts = RegExp(r'^(\d{1,2}):([0-5]\d)$').firstMatch(input.trim());
  if (parts == null) return null;
  final seconds = int.parse(parts[1]!) * 60 + int.parse(parts[2]!);
  return seconds > 0 ? seconds : null;
}
