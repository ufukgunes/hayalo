import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import 'theme.dart';

/// [number] (100–999) written in words, from the word lists in the ARB
/// files; `null` when the current language does not provide them.
String? numberInWords(AppLocalizations l10n, int number) {
  List<String> list(String csv) => [for (final w in csv.split(',')) w.trim()];
  final hundreds = list(l10n.gateHundreds);
  final tens = list(l10n.gateTens);
  final teens = list(l10n.gateTeens);
  final ones = list(l10n.gateOnes);
  if ([hundreds, tens, teens, ones].any((l) => l.length != 9)) return null;
  if (number < 100 || number > 999) return null;
  final h = number ~/ 100;
  final t = number ~/ 10 % 10;
  final o = number % 10;
  final String rest;
  if (t == 1 && o > 0) {
    rest = teens[o - 1];
  } else if (t == 0) {
    rest = o == 0 ? '' : ones[o - 1];
  } else {
    rest = o == 0
        ? tens[t - 1]
        : '${tens[t - 1]}${l10n.gateTensJoin}${ones[o - 1]}';
  }
  return rest.isEmpty ? hundreds[h - 1] : '${hundreds[h - 1]} $rest';
}

/// Parental gate (SPEC §6): a two-digit multiplication, or a three-digit
/// number written in words to type as digits — both beyond a young child. Resolves to `true` only when it was answered correctly.
Future<bool> showParentGate(BuildContext context, Random random) async {
  final passed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ParentGateDialog(random),
  );
  return passed ?? false;
}

class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog(this.random);

  final Random random;

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  final TextEditingController _answer = TextEditingController();
  late int _a;
  late int _b;

  /// Words variant: the number to type, and how it is written.
  int? _number;
  bool _wrong = false;

  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Needs the language, so not in initState; but only once: this runs
    // again whenever e.g. the keyboard changes the screen insets.
    if (_asked) return;
    _asked = true;
    _ask();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _ask() {
    _a = 12 + widget.random.nextInt(8); // 12–19
    _b = 3 + widget.random.nextInt(7); // 3–9
    // 200–999 with no zero digit: "dört yüz yetmiş sekiz", never an easy
    // "yüz altı".
    final number =
        (2 + widget.random.nextInt(8)) * 100 +
        (2 + widget.random.nextInt(8)) * 10 +
        1 +
        widget.random.nextInt(9);
    _number =
        widget.random.nextBool() && numberInWords(context.l10n, number) != null
        ? number
        : null;
  }

  int get _expected => _number ?? _a * _b;

  void _submit() {
    if (int.tryParse(_answer.text.trim()) == _expected) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _wrong = true;
      _answer.clear();
      _ask();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.gateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.gateBody),
          const SizedBox(height: 16),
          Center(
            child: Text(
              _number == null
                  ? l10n.gateQuestion(_a, _b)
                  : l10n.gateWords(numberInWords(l10n, _number!)!),
              key: const Key('gate-question'),
              textAlign: TextAlign.center,
              style: _number == null
                  ? Theme.of(context).textTheme.headlineMedium
                  : Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('gate-answer'),
            controller: _answer,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.gateAnswer,
              errorText: _wrong ? l10n.gateWrong : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('gate-cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('gate-ok'),
          onPressed: _submit,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
