
import 'package:flutter/material.dart';

void main() {
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Unit Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// HOME SCREEN
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final types = ['Length', 'Weight', 'Temperature'];
    final icons = [
      Icons.straighten,
      Icons.scale,
      Icons.thermostat,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.swap_horiz,
              size: 75,
              color: Colors.indigo,
            ),
            const SizedBox(height: 12),
            const Text(
              'Choose a Converter',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            ...List.generate(types.length, (index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: ListTile(
                  leading: Icon(
                    icons[index],
                    color: Colors.indigo,
                    size: 30,
                  ),
                  title: Text(types[index]),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConverterScreen(
                          type: types[index],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// REUSABLE CONVERTER SCREEN
class ConverterScreen extends StatefulWidget {
  final String type;

  const ConverterScreen({
    super.key,
    required this.type,
  });

  @override
  State<ConverterScreen> createState() =>
      _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController controller =
      TextEditingController();

  late List<String> units;
  late String fromUnit;
  late String toUnit;

  String result = 'Result will appear here';

  @override
  void initState() {
    super.initState();

    if (widget.type == 'Length') {
      units = ['Meters', 'Kilometers', 'Centimeters', 'Miles'];
    } else if (widget.type == 'Weight') {
      units = ['Kilograms', 'Grams', 'Pounds', 'Ounces'];
    } else {
      units = ['Celsius', 'Fahrenheit', 'Kelvin'];
    }

    fromUnit = units[0];
    toUnit = units[1];
  }

  // CONVERSION FUNCTIONS
  double convertLength(
    double value,
    String from,
    String to,
  ) {
    const factors = {
      'Meters': 1.0,
      'Kilometers': 1000.0,
      'Centimeters': 0.01,
      'Miles': 1609.344,
    };

    return value * factors[from]! / factors[to]!;
  }

  double convertWeight(
    double value,
    String from,
    String to,
  ) {
    const factors = {
      'Kilograms': 1.0,
      'Grams': 0.001,
      'Pounds': 0.45359237,
      'Ounces': 0.028349523125,
    };

    return value * factors[from]! / factors[to]!;
  }

  double convertTemperature(
    double value,
    String from,
    String to,
  ) {
    double celsius;

    if (from == 'Celsius') {
      celsius = value;
    } else if (from == 'Fahrenheit') {
      celsius = (value - 32) * 5 / 9;
    } else {
      celsius = value - 273.15;
    }

    if (to == 'Celsius') return celsius;
    if (to == 'Fahrenheit') {
      return celsius * 9 / 5 + 32;
    }

    return celsius + 273.15;
  }

  void calculate() {
    final value = double.tryParse(controller.text.trim());

    if (value == null) {
      setState(() {
        result = 'Please enter a valid number';
      });
      return;
    }

    if (widget.type == 'Temperature' && value < 0 &&
        fromUnit == 'Kelvin') {
      setState(() {
        result = 'Kelvin cannot be below zero';
      });
      return;
    }

    double converted;

    if (widget.type == 'Length') {
      converted = convertLength(value, fromUnit, toUnit);
    } else if (widget.type == 'Weight') {
      converted = convertWeight(value, fromUnit, toUnit);
    } else {
      converted = convertTemperature(value, fromUnit, toUnit);
    }

    setState(() {
      result =
          '${converted.toStringAsFixed(4)} $toUnit';
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.type} Converter'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),
            Icon(
              widget.type == 'Length'
                  ? Icons.straighten
                  : widget.type == 'Weight'
                      ? Icons.scale
                      : Icons.thermostat,
              size: 70,
              color: Colors.indigo,
            ),
            const SizedBox(height: 25),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Enter value',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
              onChanged: (_) => calculate(),
            ),
            const SizedBox(height: 20),
            const Text('From Unit'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: fromUnit,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: units.map((unit) {
                return DropdownMenuItem(
                  value: unit,
                  child: Text(unit),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  fromUnit = value;
                });
                calculate();
              },
            ),
            const SizedBox(height: 18),
            const Text('To Unit'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: toUnit,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: units.map((unit) {
                return DropdownMenuItem(
                  value: unit,
                  child: Text(unit),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  toUnit = value;
                });
                calculate();
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: calculate,
              icon: const Icon(Icons.calculate),
              label: const Text('Convert'),
            ),
            const SizedBox(height: 22),
            Card(
              color: Colors.indigo.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'CONVERSION RESULT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      result,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
