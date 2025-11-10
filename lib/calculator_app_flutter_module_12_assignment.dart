import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

String _calculateExpression(String expression) {
  try {
    final p = Parser();
    final exp = p.parse(expression);
    final cm = ContextModel();
    final eval = exp.evaluate(EvaluationType.REAL, cm);
    return eval.toStringAsFixed(eval.truncateToDouble() == eval ? 0 : 2);
  } catch (e) {
    return 'Error';
  }
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool _isDarkTheme = false;

  void _toggleTheme() {
    setState(() {
      _isDarkTheme = !_isDarkTheme;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: Colors.indigo.shade600,
          secondary: Colors.orange.shade700,
          surface: Colors.white,
          background: Colors.grey.shade100,
          surfaceVariant: Colors.grey.shade200,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.black,
          onBackground: Colors.black,
          onSurfaceVariant: Colors.black87,
          error: Colors.redAccent,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey.shade100,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Colors.lightBlue.shade300,
          secondary: Colors.orange.shade600,
          surface: Colors.black,
          background: Colors.grey.shade900,
          surfaceVariant: Colors.grey.shade800,
          onPrimary: Colors.black,
          onSecondary: Colors.white,
          onSurface: Colors.white,
          onBackground: Colors.white,
          onSurfaceVariant: Colors.white70,
          error: Colors.red.shade400,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey.shade900,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      themeMode: _isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      home: CalculatorScreen(
        onThemeToggle: _toggleTheme,
        isDarkTheme: _isDarkTheme,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkTheme;

  const CalculatorScreen(
      {super.key, required this.onThemeToggle, required this.isDarkTheme});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String input = '';
  String result = '';

  void _onButtonPressed(String text) {
    if (text == '=') {
      _calculateResult();
      return;
    }
    setState(() {
      if (text == 'AC') {
        input = '';
        result = '';
      } else if (text == '⌫') {
        if (input.isNotEmpty) {
          input = input.substring(0, input.length - 1);
        }
      } else {
        if (input.isNotEmpty) {
          String lastChar = input[input.length - 1];
          if (_isOperator(lastChar) && _isOperator(text)) {
            input = input.substring(0, input.length - 1) + text;
            return;
          }
        }
        if (result.isNotEmpty && !_isOperator(text) && text != '.' && text != 'AC' && text != '⌫') {
          input = text;
          result = '';
        } else {
          input += text;
        }
      }
    });
  }

  bool _isOperator(String s) {
    return s == '+' || s == '−' || s == '×' || s == '÷';
  }

  void _calculateResult() async {
    String expression =
    input.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
    try {
      final resultString = await compute(_calculateExpression, expression);
      setState(() {
        result = resultString;
      });
    } catch (e) {
      setState(() {
        result = 'Error';
      });
    }
  }

  Widget _buildCalcButton(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CalculatorButton(
          text: text,
          onPressed: () => _onButtonPressed(text),
          isOperator: _isOperator(text),
          isAction: text == 'AC' || text == '⌫',
          isEquals: text == '=',
          isWide: flex > 1,
          isDarkTheme: widget.isDarkTheme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text('Flutter Calculator'),
        actions: [
          IconButton(
            icon: Icon(
                widget.isDarkTheme ? Icons.light_mode : Icons.dark_mode,
                color: widget.isDarkTheme ? Colors.yellow : Colors.black87),
            onPressed: widget.onThemeToggle,
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                color: colorScheme.surface,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.fitWidth,
                      child: Text(
                        input.isEmpty && result.isEmpty ? '0' : input,
                        style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w300,
                            color: colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FittedBox(
                      fit: BoxFit.fitWidth,
                      child: Text(
                        result.isEmpty ? '0' : result,
                        style: TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                color: colorScheme.background,
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: <Widget>[
                    _buildButtonRow(['AC', '⌫', '÷', '×']),
                    _buildButtonRow(['7', '8', '9', '−']),
                    _buildButtonRow(['4', '5', '6', '+']),
                    _buildButtonRow(['1', '2', '3', '.']),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _buildCalcButton('0', flex: 2),
                          _buildCalcButton('=', flex: 2),
                        ],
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

  Widget _buildButtonRow(List<String> texts) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: texts.map((text) => _buildCalcButton(text)).toList(),
      ),
    );
  }
}

class CalculatorButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isOperator;
  final bool isAction;
  final bool isEquals;
  final bool isWide;
  final bool isDarkTheme;

  const CalculatorButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isOperator = false,
    this.isAction = false,
    this.isEquals = false,
    this.isWide = false,
    required this.isDarkTheme,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color? backgroundColor;
    Color? foregroundColor;

    if (isEquals) {
      backgroundColor = colorScheme.primary;
      foregroundColor = isDarkTheme ? Colors.black : colorScheme.onPrimary;
    } else if (isOperator) {
      backgroundColor = colorScheme.secondary;
      foregroundColor = colorScheme.onSecondary;
    } else if (isAction) {
      backgroundColor = colorScheme.error;
      foregroundColor = colorScheme.onError;
    } else {
      if (isDarkTheme) {
        backgroundColor = Colors.white;
        foregroundColor = Colors.black;
      } else {
        backgroundColor = colorScheme.surfaceVariant;
        foregroundColor = colorScheme.onSurfaceVariant;
      }
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)
        ),
        padding: const EdgeInsets.all(12),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
      ),
      child: Text(text),
    );
  }
}