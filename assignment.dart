import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BmiCalculatorPage extends StatefulWidget {
  const BmiCalculatorPage({super.key});

  @override
  State<BmiCalculatorPage> createState() => _BmiCalculatorPageState();
}

class _BmiCalculatorPageState extends State<BmiCalculatorPage> {
  // Controllers
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final feetController = TextEditingController();
  final inchController = TextEditingController();

  // Toggles
  String weightUnit = "kg";        // kg or lb
  String heightUnit = "cm";        // m, cm, ft

  double? resultBmi;
  String bmiCategory = "";
  Color bmiColor = Colors.green;

  // --- Conversions ---
  double poundsToKg(double lb) => lb * 0.45359237;
  double cmToMeters(double cm) => cm / 100;
  double feetInchToMeters(double ft, double inch) =>
      ((ft * 12 + inch) * 0.0254);

  // Category + Color
  void evaluateCategory(double bmi) {
    if (bmi < 18.5) {
      bmiCategory = "Underweight";
      bmiColor = Colors.blue;
    } else if (bmi < 25) {
      bmiCategory = "Normal";
      bmiColor = Colors.green;
    } else if (bmi < 30) {
      bmiCategory = Colors.orange.value != null ? "Overweight" : "Overweight";
      bmiColor = Colors.orange;
    } else {
      bmiCategory = "Obese";
      bmiColor = Colors.red;
    }
  }

  void calculateBMI() {
    try {
      double? weight = double.tryParse(weightController.text);

      if (weight == null) {
        showError("Please enter valid weight");
        return;
      }

      // Convert weight to kg
      double weightKg = weightUnit == "kg" ? weight : poundsToKg(weight);

      // Convert height to meters
      double heightM = 0;

      if (heightUnit == "m") {
        double? h = double.tryParse(heightController.text);
        if (h == null) return showError("Invalid height");
        heightM = h;
      }

      else if (heightUnit == "cm") {
        double? h = double.tryParse(heightController.text);
        if (h == null) return showError("Invalid height");
        heightM = cmToMeters(h);
      }

      else if (heightUnit == "ft") {
        double? ft = double.tryParse(feetController.text);
        double? inch = double.tryParse(inchController.text);

        if (ft == null || inch == null) {
          return showError("Invalid feet/inch values");
        }

        // Auto inch → feet carry
        if (inch >= 12) {
          ft += (inch ~/ 12);
          inch = inch % 12;
          feetController.text = ft.toString();
          inchController.text = inch.toString();
        }

        heightM = feetInchToMeters(ft, inch);
      }

      if (heightM <= 0) {
        showError("Height must be greater than zero");
        return;
      }

      // BMI Calculation
      double bmi = weightKg / (heightM * heightM);
      bmi = double.parse(bmi.toStringAsFixed(1)); // round to 1 decimal

      setState(() {
        resultBmi = bmi;
      });

      evaluateCategory(bmi);

    } catch (e) {
      showError("Something went wrong");
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BMI Calculator")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- Weight ----------------
            const Text("Weight"),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                    ],
                    decoration: const InputDecoration(
                      labelText: "Enter weight",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Unit Toggle
                DropdownButton<String>(
                  value: weightUnit,
                  items: const [
                    DropdownMenuItem(value: "kg", child: Text("kg")),
                    DropdownMenuItem(value: "lb", child: Text("lb")),
                  ],
                  onChanged: (v) => setState(() => weightUnit = v!),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ---------------- Height ----------------
            const Text("Height"),
            Row(
              children: [
                DropdownButton<String>(
                  value: heightUnit,
                  items: const [
                    DropdownMenuItem(value: "m", child: Text("Meters")),
                    DropdownMenuItem(value: "cm", child: Text("Centimeters")),
                    DropdownMenuItem(value: "ft", child: Text("Feet + Inch")),
                  ],
                  onChanged: (v) => setState(() => heightUnit = v!),
                ),
              ],
            ),

            if (heightUnit == "m" || heightUnit == "cm")
              TextField(
                controller: heightController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ],
                decoration: const InputDecoration(
                  labelText: "Enter height",
                  border: OutlineInputBorder(),
                ),
              ),

            if (heightUnit == "ft")
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feetController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: const InputDecoration(
                        labelText: "Feet",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: inchController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                      decoration: const InputDecoration(
                        labelText: "Inches",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: calculateBMI,
                child: const Text("Calculate BMI"),
              ),
            ),

            const SizedBox(height: 20),

            if (resultBmi != null)
              Card(
                color: bmiColor.withOpacity(0.2),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        "BMI: ${resultBmi!.toStringAsFixed(1)}",
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(
                          bmiCategory,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: bmiColor,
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
