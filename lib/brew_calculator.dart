enum BrewMethod { v60, frenchPress, espresso }

class BrewResult {
  final double coffeeGrams;
  final double waterMl;
  final double bloomMl;
  final int tempC;
  final double ratio; // water parts per 1 part coffee

  const BrewResult({
    required this.coffeeGrams,
    required this.waterMl,
    required this.bloomMl,
    required this.tempC,
    required this.ratio,
  });
}

class BrewCalculator {
  // Base water:coffee ratio for each method (1:16 means 16 g water per 1 g coffee)
  static const Map<BrewMethod, double> _baseRatio = {
    BrewMethod.v60: 16,
    BrewMethod.frenchPress: 12,
    BrewMethod.espresso: 2,
  };

  static const Map<BrewMethod, int> _tempC = {
    BrewMethod.v60: 94,
    BrewMethod.frenchPress: 93,
    BrewMethod.espresso: 93,
  };

  static String label(BrewMethod m) => switch (m) {
        BrewMethod.v60 => 'V60',
        BrewMethod.frenchPress => 'French Press',
        BrewMethod.espresso => 'Espresso',
      };

  // Slider ranges (ml) so each method has sensible values
  static double minVolume(BrewMethod m) =>
      m == BrewMethod.espresso ? 20 : 100;

  static double maxVolume(BrewMethod m) =>
      m == BrewMethod.espresso ? 80 : 500;

  static double defaultVolume(BrewMethod m) =>
      m == BrewMethod.espresso ? 36 : 250;

  /// strength: 0.0 (light) to 1.0 (strong). Stronger = less water per gram.
  static BrewResult calculate({
    required BrewMethod method,
    required double volumeMl,
    required double strength,
  }) {
    final s = strength.clamp(0.0, 1.0).toDouble();
    final ratio = _baseRatio[method]! * (1.15 - 0.3 * s);
    final temp = _tempC[method]!;

    // Guard: empty or zero input never crashes
    if (volumeMl <= 0) {
      return BrewResult(
        coffeeGrams: 0,
        waterMl: 0,
        bloomMl: 0,
        tempC: temp,
        ratio: ratio,
      );
    }

    final coffee = volumeMl / ratio;
    final bloom = method == BrewMethod.espresso ? 0.0 : coffee * 2;

    return BrewResult(
      coffeeGrams: coffee,
      waterMl: volumeMl,
      bloomMl: bloom,
      tempC: temp,
      ratio: ratio,
    );
  }
}