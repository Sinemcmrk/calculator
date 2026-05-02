import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculator());
}

class ScientificCalculator extends StatelessWidget {
  const ScientificCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorHome(),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  String _expression = '';
  String _result = '0';

  void _onPressed(String text) {
    setState(() {
      if (text == 'C') {
        _expression = '';
        _result = '0';
      } else if (text == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (text == '=') {
        try {
          String finalExpression = _expression;
          finalExpression = finalExpression.replaceAll('×', '*');
          finalExpression = finalExpression.replaceAll('÷', '/');
          
          // Convert sin(x), cos(x), tan(x) from Degrees to Radians
          // Example: sin(90) -> sin(90 * (3.1415926535897932 / 180))
          finalExpression = finalExpression.replaceAllMapped(
            RegExp(r'(sin|cos|tan)\(([^)]+)\)'),
            (match) => '${match.group(1)}((${match.group(2)}) * (3.1415926535897932 / 180))',
          );
          
          Parser p = Parser();
          Expression exp = p.parse(finalExpression);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          
          if (eval.isNaN || eval.isInfinite) {
            _result = 'Error';
          } else if (eval.abs() < 1e-10) {
            _result = '0'; // Handle sin(180) returning near-zero values
          } else if (eval == eval.toInt()) {
            _result = eval.toInt().toString();
          } else {
            _result = eval.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
          }
        } catch (e) {
          _result = 'Error';
        }
      } else {
        _expression += text;
      }
    });
  }

  Widget _buildButton(String text, Color color, {int flex = 1, Color textColor = Colors.white}) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
          onPressed: () => _onPressed(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Display Area
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Scientific Calculator',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const Spacer(),
                    Text(
                      _expression,
                      style: const TextStyle(color: Colors.white70, fontSize: 24),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        _result,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Divider
            Container(height: 1, color: Colors.grey[800]),
            // Buttons Area
            Column(
              children: [
                Row(
                  children: [
                    _buildButton('sin(', Color(0xFF536D7A)),
                    _buildButton('cos(', Color(0xFF536D7A)),
                    _buildButton('tan(', Color(0xFF536D7A)),
                    _buildButton('log(', Color(0xFF536D7A)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('sqrt(', Color(0xFF536D7A)),
                    _buildButton('^', Color(0xFF536D7A)),
                    _buildButton('(', Color(0xFF536D7A)),
                    _buildButton(')', Color(0xFF536D7A)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('7', Color(0xFF262626)),
                    _buildButton('8', Color(0xFF262626)),
                    _buildButton('9', Color(0xFF262626)),
                    _buildButton('+', Color(0xFFFA9526)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('4', Color(0xFF262626)),
                    _buildButton('5', Color(0xFF262626)),
                    _buildButton('6', Color(0xFF262626)),
                    _buildButton('×', Color(0xFFFA9526)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('1', Color(0xFF262626)),
                    _buildButton('2', Color(0xFF262626)),
                    _buildButton('3', Color(0xFF262626)),
                    _buildButton('-', Color(0xFFFA9526)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('0', Color(0xFF262626)),
                    _buildButton('.', Color(0xFF262626)),
                    _buildButton('⌫', Color(0xFFF35151)),
                    _buildButton('÷', Color(0xFFFA9526)),
                  ],
                ),
                Row(
                  children: [
                    _buildButton('C', Color(0xFFF35151), flex: 2),
                    _buildButton('=', Color(0xFF43A047), flex: 2),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
