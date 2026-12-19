import 'dart:math';

import 'package:home/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

enum _PasswordCharacterGroup {
  lowercase('a-z', 'abcdefghijklmnopqrstuvwxyz'),
  uppercase('A-Z', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'),
  numbers('0-9', '0123456789'),
  symbols('Symbols', r'!@#$%^&*()-_=+[]{};:,.?~');

  const _PasswordCharacterGroup(this.label, this.characters);

  final String label;
  final String characters;
}

class PasswordGeneratorDialog extends StatefulWidget {
  const PasswordGeneratorDialog({super.key});

  @override
  State<PasswordGeneratorDialog> createState() =>
      _PasswordGeneratorDialogState();
}

class _PasswordGeneratorDialogState extends State<PasswordGeneratorDialog> {
  static const _minPasswordLength = 8;
  static const _maxPasswordLength = 64;

  var _passwordLength = 20;
  final _selectedGroups = Set<_PasswordCharacterGroup>.of(
    _PasswordCharacterGroup.values,
  );
  String? _generatedPassword;

  void _generate() {
    if (_selectedGroups.isEmpty) return;

    final random = Random.secure();
    final groups = _PasswordCharacterGroup.values
        .where(_selectedGroups.contains)
        .toList();
    final availableCharacters = groups
        .expand((group) => group.characters.split(''))
        .toList();
    final password = [
      for (final group in groups)
        group.characters[random.nextInt(group.characters.length)],
      for (var index = groups.length; index < _passwordLength; index++)
        availableCharacters[random.nextInt(availableCharacters.length)],
    ]..shuffle(random);

    setState(() => _generatedPassword = password.join());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return AlertDialog(
      title: const Text('Generate password'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose character types and password length.'),
            SizedBox(height: tokens.spaceSm),
            Text(
              'Length: $_passwordLength characters',
              style: context.textStyles.titleSmall,
            ),
            AppSlider(
              min: _minPasswordLength.toDouble(),
              max: _maxPasswordLength.toDouble(),
              divisions: _maxPasswordLength - _minPasswordLength,
              value: _passwordLength.toDouble(),
              label: '$_passwordLength',
              onChanged: (value) {
                setState(() {
                  _passwordLength = value.round();
                  _generatedPassword = null;
                });
              },
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('8'), Text('64')],
            ),
            SizedBox(height: tokens.spaceSm),
            Wrap(
              direction: .horizontal,
              alignment: .start,
              runAlignment: .start,
              spacing: tokens.spaceMd,
              runSpacing: tokens.spaceMd,
              children: List.generate(_PasswordCharacterGroup.values.length, (
                index,
              ) {
                final group = _PasswordCharacterGroup.values[index];

                return Row(
                  spacing: tokens.spaceSm,
                  mainAxisSize: .min,
                  children: [
                    SizedBox(
                      width: 24.0,
                      height: 24.0,
                      child: Checkbox(
                        value: _selectedGroups.contains(group),
                        visualDensity: .compact,
                        onChanged: (selected) {
                          setState(() {
                            if (selected ?? false) {
                              _selectedGroups.add(group);
                            } else {
                              _selectedGroups.remove(group);
                            }

                            _generatedPassword = null;
                          });
                        },
                      ),
                    ),
                    Text(group.label),
                  ],
                );
              }),
            ),
            // for (final group in _PasswordCharacterGroup.values)
            //   CheckboxListTile(
            //     contentPadding: EdgeInsets.zero,
            //     title: Text(group.label),
            //     value: _selectedGroups.contains(group),
            //     onChanged: (selected) {
            //       setState(() {
            //         if (selected ?? false) {
            //           _selectedGroups.add(group);
            //         } else {
            //           _selectedGroups.remove(group);
            //         }
            //         _generatedPassword = null;
            //       });
            //     },
            //   ),
            if (_generatedPassword case final generatedPassword?) ...[
              SizedBox(height: tokens.spaceSm),
              Text('Generated password', style: context.textStyles.titleSmall),
              SizedBox(height: tokens.spaceXs),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(tokens.spaceMd),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(tokens.radiusMd),
                ),
                child: SelectableText(generatedPassword),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _selectedGroups.isEmpty ? null : _generate,
          child: Text(_generatedPassword == null ? 'Generate' : 'Regenerate'),
        ),
        if (_generatedPassword != null)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_generatedPassword),
            child: const Text('Use password'),
          ),
      ],
    );
  }
}
