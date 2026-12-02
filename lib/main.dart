import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10131A),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _operator;
  bool _startNewNumber = false;
  final List<String> _history = [];

  void _input(String value) {
    setState(() {
      if (_display == 'Error') {
        _clear();
      }

      switch (value) {
        case 'AC':
          _clear();
          break;
        case 'DEL':
          _deleteLast();
          break;
        case '+/-':
          _toggleSign();
          break;
        case '%':
          _applyPercent();
          break;
        case '+':
        case '−':
        case '×':
        case '÷':
          _chooseOperator(value);
          break;
        case '=':
          _calculate();
          break;
        case '.':
          _addDecimal();
          break;
        default:
          _addDigit(value);
      }
    });
  }

  void _clear() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _operator = null;
    _startNewNumber = false;
  }

  void _deleteLast() {
    if (_startNewNumber || _display.length == 1) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
      if (_display == '-') _display = '0';
    }
    _startNewNumber = false;
  }

  void _toggleSign() {
    if (_display == '0') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value != null) _display = _format(value / 100);
    _startNewNumber = true;
  }

  void _chooseOperator(String operator) {
    final value = double.tryParse(_display);
    if (value == null) return;

    if (_storedValue != null && _operator != null && !_startNewNumber) {
      _evaluate();
    } else {
      _storedValue = value;
    }

    _operator = operator;
    _expression = '${_format(_storedValue!)} $operator';
    _startNewNumber = true;
  }

  void _calculate() {
    if (_storedValue == null || _operator == null) return;

    final firstValue = _storedValue!;
    final secondValue = double.tryParse(_display);
    if (secondValue == null) return;

    final calculation =
        '${_format(firstValue)} $_operator ${_format(secondValue)} =';
    _expression = calculation;
    _evaluate();
    if (_display != 'Error') {
      _history.insert(0, '$calculation $_display');
    }
    _storedValue = null;
    _operator = null;
    _startNewNumber = true;
  }

  void _showHistory() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1E28),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Historial',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (_history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Aún no hay operaciones'),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _history.length,
                    separatorBuilder: (_, __) =>
                        const Divider(color: Color(0xFF353B49)),
                    itemBuilder: (context, index) => Text(
                      _history[index],
                      style: const TextStyle(
                        color: Color(0xFFB7BECE),
                        fontSize: 18,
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

  void _evaluate() {
    final firstValue = _storedValue!;
    final secondValue = double.tryParse(_display);
    if (secondValue == null) return;

    double? result;
    switch (_operator) {
      case '+':
        result = firstValue + secondValue;
        break;
      case '−':
        result = firstValue - secondValue;
        break;
      case '×':
        result = firstValue * secondValue;
        break;
      case '÷':
        if (secondValue == 0) {
          _display = 'Error';
          _expression = 'No se puede dividir entre 0';
          _storedValue = null;
          _operator = null;
          _startNewNumber = true;
          return;
        }
        result = firstValue / secondValue;
        break;
    }

    if (result != null) {
      _display = _format(result);
      _storedValue = result;
    }
  }

  void _addDecimal() {
    if (_startNewNumber) {
      _display = '0.';
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display = '$_display.';
    }
  }

  void _addDigit(String digit) {
    if (_startNewNumber || _display == '0') {
      _display = digit;
      _startNewNumber = false;
    } else {
      _display += digit;
    }
  }

  String _format(double value) {
    if (!value.isFinite) return 'Error';
    var formatted = value.toStringAsFixed(8);
    if (formatted.contains('.')) {
      formatted = formatted
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
    }
    return formatted == '-0' ? '0' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calculate_outlined,
                    color: Color(0xFF9B8CFF),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'CALCULADORA',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFFADB3C2),
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: const ValueKey('calculator-history-button'),
                    tooltip: 'Historial',
                    onPressed: _showHistory,
                    icon: const Icon(Icons.history_rounded),
                    color: const Color(0xFFADB3C2),
                  ),
                  IconButton(
                    tooltip: 'Borrar todo',
                    onPressed: () => _input('AC'),
                    icon: const Icon(Icons.restart_alt_rounded),
                    color: const Color(0xFFADB3C2),
                  ),
                ],
              ),
              Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28, top: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 28,
                          child: FittedBox(
                            alignment: Alignment.centerRight,
                            child: Text(
                              _expression,
                              style: const TextStyle(
                                color: Color(0xFF8A91A2),
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            alignment: Alignment.centerRight,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _display,
                              key: const ValueKey('calculator-display'),
                              style: const TextStyle(
                                color: Color(0xFFF4F5FA),
                                fontSize: 68,
                                fontWeight: FontWeight.w300,
                                letterSpacing: -2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    _buildRow(['AC', '+/-', '%', '÷']),
                    _buildRow(['7', '8', '9', '×']),
                    _buildRow(['4', '5', '6', '−']),
                    _buildRow(['1', '2', '3', '+']),
                    _buildBottomRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> labels) {
    return Expanded(
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0) const SizedBox(width: 12),
            Expanded(child: _button(labels[index])),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomRow() {
    return Expanded(
      child: Row(
        children: [
          Expanded(flex: 2, child: _button('0')),
          const SizedBox(width: 12),
          Expanded(child: _button('.')),
          const SizedBox(width: 12),
          Expanded(child: _button('=')),
        ],
      ),
    );
  }

  Widget _button(String label) {
    final isOperator = const ['÷', '×', '−', '+', '='].contains(label);
    final isUtility = const ['AC', '+/-', '%'].contains(label);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: CalculatorButton(
        key: ValueKey('calculator-button-$label'),
        label: label,
        onPressed: () => _input(label),
        backgroundColor: isOperator
            ? const Color(0xFF7765E8)
            : isUtility
            ? const Color(0xFF252A36)
            : const Color(0xFF1A1E28),
        foregroundColor: isUtility
            ? const Color(0xFFB7BECE)
            : const Color(0xFFF4F5FA),
      ),
    );
  }
}

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    required this.label,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
