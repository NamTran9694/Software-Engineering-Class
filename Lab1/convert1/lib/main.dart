import 'package:flutter/material.dart';

void main() {
  runApp(const UnitConverterApp());
}

/// A simple conversion app for distance and weight.
/// Demonstrates Flutter UI, form validation, and basic state management.
class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const ConverterHomePage(),
    );
  }
}

/// Measurement categories supported by the app.
enum MeasurementType { distance, weight }

/// Conversion direction: metric -> imperial, or imperial -> metric.
enum ConversionDirection { metricToImperial, imperialToMetric }

class ConverterHomePage extends StatefulWidget {
  const ConverterHomePage({super.key});

  @override
  State<ConverterHomePage> createState() => _ConverterHomePageState();
}

class _ConverterHomePageState extends State<ConverterHomePage> {
  final TextEditingController _inputController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  MeasurementType _measurementType = MeasurementType.distance;
  ConversionDirection _direction = ConversionDirection.imperialToMetric;

  String _resultText = '';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  /// Converts the user input based on selected measurement and direction.
  void _convert() {
    // Validate form before converting.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final double inputValue = double.parse(_inputController.text.trim());

    final _ConversionOutcome outcome = _performConversion(
      inputValue,
      _measurementType,
      _direction,
    );

    setState(() {
      _resultText =
          '${outcome.inputLabel}: ${outcome.inputFormatted}\n'
          '${outcome.outputLabel}: ${outcome.outputFormatted}';
    });
  }

  void _clear() {
    setState(() {
      _inputController.clear();
      _resultText = '';
    });
  }

  /// Performs the actual math conversion and returns labels + formatted numbers.
  _ConversionOutcome _performConversion(
    double value,
    MeasurementType type,
    ConversionDirection direction,
  ) {
    // Constants (using widely accepted conversion factors)
    const double milesToKm = 1.609344;
    const double poundsToKg = 0.45359237;

    String inputLabel;
    String outputLabel;
    double outputValue;

    if (type == MeasurementType.distance) {
      if (direction == ConversionDirection.imperialToMetric) {
        // miles -> kilometers
        inputLabel = 'Miles';
        outputLabel = 'Kilometers';
        outputValue = value * milesToKm;
      } else {
        // kilometers -> miles
        inputLabel = 'Kilometers';
        outputLabel = 'Miles';
        outputValue = value / milesToKm;
      }
    } else {
      if (direction == ConversionDirection.imperialToMetric) {
        // pounds -> kilograms
        inputLabel = 'Pounds';
        outputLabel = 'Kilograms';
        outputValue = value * poundsToKg;
      } else {
        // kilograms -> pounds
        inputLabel = 'Kilograms';
        outputLabel = 'Pounds';
        outputValue = value / poundsToKg;
      }
    }

    return _ConversionOutcome(
      inputLabel: inputLabel,
      outputLabel: outputLabel,
      inputValue: value,
      outputValue: outputValue,
    );
  }

  String get _inputHintText {
    if (_measurementType == MeasurementType.distance) {
      return _direction == ConversionDirection.imperialToMetric
          ? 'Enter miles'
          : 'Enter kilometers';
    }
    return _direction == ConversionDirection.imperialToMetric
        ? 'Enter pounds'
        : 'Enter kilograms';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unit Converter'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCard(
                title: 'Choose Conversion',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Measurement Type',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      children: [
                        ChoiceChip(
                          label: const Text('Distance'),
                          selected:
                              _measurementType == MeasurementType.distance,
                          onSelected: (_) {
                            setState(() {
                              _measurementType = MeasurementType.distance;
                              _resultText = '';
                            });
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Weight'),
                          selected: _measurementType == MeasurementType.weight,
                          onSelected: (_) {
                            setState(() {
                              _measurementType = MeasurementType.weight;
                              _resultText = '';
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Direction',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ConversionDirection>(
                      initialValue: _direction,
                      items: const [
                        DropdownMenuItem(
                          value: ConversionDirection.imperialToMetric,
                          child: Text('Imperial → Metric'),
                        ),
                        DropdownMenuItem(
                          value: ConversionDirection.metricToImperial,
                          child: Text('Metric → Imperial'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _direction = value;
                          _resultText = '';
                        });
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                title: 'Enter Value',
                child: Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _inputController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: false,
                    ),
                    decoration: InputDecoration(
                      hintText: _inputHintText,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.edit),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Please enter a number.';
                      final parsed = double.tryParse(text);
                      if (parsed == null) return 'Invalid number format.';
                      if (parsed < 0)
                        return 'Please enter a non-negative value.';
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _convert,
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Convert'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _clear,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildCard(
                  title: 'Result',
                  child: Center(
                    child: Text(
                      _resultText.isEmpty ? 'No conversion yet.' : _resultText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Helper model to keep conversion results organized and readable.
class _ConversionOutcome {
  final String inputLabel;
  final String outputLabel;
  final double inputValue;
  final double outputValue;

  _ConversionOutcome({
    required this.inputLabel,
    required this.outputLabel,
    required this.inputValue,
    required this.outputValue,
  });

  String get inputFormatted =>
      inputValue.toStringAsFixed(4).replaceAll(RegExp(r'\.?0+$'), '');
  String get outputFormatted =>
      outputValue.toStringAsFixed(4).replaceAll(RegExp(r'\.?0+$'), '');
}
