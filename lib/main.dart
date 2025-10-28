import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.dark,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Display / input
  String display = '0';
  String _current = '0'; // current number being typed

  // Precedence-aware running state:
  // We accumulate a "factor" chain for * and /,
  // and fold those into "total" with + and -.
  double? _total;              // running sum for +/-
  String? _pendingAddSub;      // '+' or '-'
  double? _factor;             // running factor for */ chain
  String? _pendingMulDiv;      // '×' or '÷'

  static const int _maxChars = 8;

  // ---------- helpers ----------
  bool _fits(String s) => s.length <= _maxChars;

  String _fmt(double x) {
    // Normalize representation, trim trailing zeros
    if (x.isNaN || x.isInfinite) return 'ERROR';
    String s;
    // Try a few fixed precisions and pick the shortest that fits
    for (final prec in [0, 1, 2, 3, 4, 5, 6]) {
      s = x.toStringAsFixed(prec);
      if (s.contains('.')) {
        s = s.replaceFirst(RegExp(r'\.?0+$'), '');
      }
      if (_fits(s)) return s;
    }
    // Fall back to plain toString; if still too long => OVERFLOW
    s = x.toString();
    if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return _fits(s) ? s : 'OVERFLOW';
  }

  void _setDisplayStr(String s) {
    setState(() => display = s);
  }

  void _resetAll() {
    setState(() {
      display = '0';
      _current = '0';
      _total = null;
      _pendingAddSub = null;
      _factor = null;
      _pendingMulDiv = null;
    });
  }

  void _error() {
    _resetAll();
    _setDisplayStr('ERROR');
  }

  void _overflow() {
    _resetAll();
    _setDisplayStr('OVERFLOW');
  }

  // Push the current typed number into factor chain with pending * or ÷
  bool _pushCurrentIntoFactor() {
    final v = double.tryParse(_current);
    if (v == null) {
      _error();
      return false;
    }
    if (_factor == null) {
      _factor = v;
    } else {
      if (_pendingMulDiv == '×') {
        _factor = (_factor! * v);
      } else if (_pendingMulDiv == '÷') {
        if (v == 0) {
          _error();
          return false;
        }
        _factor = (_factor! / v);
      } else {
        // no pending mul/div, replace factor
        _factor = v;
      }
    }
    _pendingMulDiv = null;
    _current = '0';
    return true;
  }

  // Fold the finished factor into the running total using pending + or -
  bool _foldFactorIntoTotal() {
    if (_factor == null) return true; // nothing to do
    if (_total == null) {
      _total = _factor;
    } else {
      if (_pendingAddSub == '+') {
        _total = (_total! + _factor!);
      } else if (_pendingAddSub == '-') {
        _total = (_total! - _factor!);
      } else {
        _total = _factor;
      }
    }
    _factor = null;
    _pendingAddSub = null;
    return true;
  }

  // ---------- input handlers ----------
  void _pressDigit(String d) {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();

    if (_current == '0') {
      _current = d;
    } else {
      final next = _current + d;
      if (!_fits(next)) return _overflow();
      _current = next;
    }
    _setDisplayStr(_current);
  }

  void _pressDot() {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    if (_current.contains('.')) return;
    final next = '$_current.';
    if (!_fits(next)) return _overflow();
    _current = next;
    _setDisplayStr(_current);
  }

  void _toggleSign() {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    if (_current == '0') return;
    _current = _current.startsWith('-') ? _current.substring(1) : '-$_current';
    if (!_fits(_current)) return _overflow();
    _setDisplayStr(_current);
  }

  void _backspace() {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    if (_current.length <= 1 || (_current.length == 2 && _current.startsWith('-'))) {
      _current = '0';
    } else {
      _current = _current.substring(0, _current.length - 1);
    }
    _setDisplayStr(_current);
  }

  // √ applies to current entry; if current is neutral, apply to last shown value
  void _pressSqrt() {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    double? v = double.tryParse(_current);
    if (v == null) {
      // try from display
      v = double.tryParse(display);
    }
    if (v == null || v < 0) return _error();
    final r = math.sqrt(v);
    final s = _fmt(r);
    if (s == 'OVERFLOW' || s == 'ERROR') return _setDisplayStr(s);
    _current = s;
    _setDisplayStr(s);
  }

  // Operators
  void _pressMulDiv(String op) async {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    // push current into factor, then mark pending mul/div
    if (!_pushCurrentIntoFactor()) return;
    _pendingMulDiv = op; // '×' or '÷'
    _setDisplayStr(op);
  }

  void _pressAddSub(String op) {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    // complete mul/div chain first
    if (!_pushCurrentIntoFactor()) return;
    if (!_foldFactorIntoTotal()) return;
    _pendingAddSub = op; // '+' or '-'
    _setDisplayStr(op);
  }

  void _pressEqual() {
    if (display == 'ERROR' || display == 'OVERFLOW') _resetAll();
    // Finish factor chain with current, fold into total, show result
    if (!_pushCurrentIntoFactor()) return;
    if (!_foldFactorIntoTotal()) return;

    final t = _total ?? 0.0;
    final s = _fmt(t);
    _setDisplayStr(s);
    if (s == 'OVERFLOW' || s == 'ERROR') {
      _resetAll();
      _setDisplayStr(s);
      return;
    }

    // Prepare for chaining: treat result as current, clear ops
    _current = s;
    _total = null;
    _factor = null;
    _pendingAddSub = null;
    _pendingMulDiv = null;
  }

  // ---------- UI ----------
  Widget _key(String label, {VoidCallback? onTap, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).colorScheme.onSurface.withOpacity(0.6);

    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Up to 8 chars • + − × ÷ • √', style: TextStyle(color: hint, fontSize: 12)),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    display,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 14),

                // Row: C, ⌫, √, ÷
                Row(children: [
                  _key('C',  onTap: _resetAll),
                  _key('⌫', onTap: _backspace),
                  _key('√',  onTap: _pressSqrt),
                  _key('÷',  onTap: () => _pressMulDiv('÷')),
                ]),
                // 7 8 9 ×
                Row(children: [
                  _key('7', onTap: () => _pressDigit('7')),
                  _key('8', onTap: () => _pressDigit('8')),
                  _key('9', onTap: () => _pressDigit('9')),
                  _key('×', onTap: () => _pressMulDiv('×')),
                ]),
                // 4 5 6 −
                Row(children: [
                  _key('4', onTap: () => _pressDigit('4')),
                  _key('5', onTap: () => _pressDigit('5')),
                  _key('6', onTap: () => _pressDigit('6')),
                  _key('−', onTap: () => _pressAddSub('-')),
                ]),
                // 1 2 3 +
                Row(children: [
                  _key('1', onTap: () => _pressDigit('1')),
                  _key('2', onTap: () => _pressDigit('2')),
                  _key('3', onTap: () => _pressDigit('3')),
                  _key('+', onTap: () => _pressAddSub('+')),
                ]),
                // 0 . = (double width)
                Row(children: [
                  _key('0', onTap: () => _pressDigit('0')),
                  _key('.', onTap: _pressDot),
                  _key('=', onTap: _pressEqual, flex: 2),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
