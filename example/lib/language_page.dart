import 'package:flutter/material.dart';

import 'models.dart';

/// What the user picked: a language [code], or null to leave it to the model.
/// Wrapped so that choosing automatic differs from going back.
typedef LanguageChoice = ({String? code});

/// The languages of one model, by name. Pops with a [LanguageChoice].
class LanguagePage extends StatefulWidget {
  const LanguagePage({
    super.key,
    required this.languages,
    required this.selected,
  });

  final List<String> languages;
  final String? selected;

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  late final _languages = [
    for (final code in widget.languages) (code: code, name: languageName(code)),
  ]..sort((a, b) => a.name.compareTo(b.name));
  var _query = '';

  Widget _tile(String title, String? code, {String? subtitle}) => ListTile(
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    trailing: widget.selected == code ? const Icon(Icons.check) : null,
    selected: widget.selected == code,
    onTap: () => Navigator.of(context).pop<LanguageChoice>((code: code)),
  );

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final matches = [
      for (final l in _languages)
        if (l.name.toLowerCase().contains(query) ||
            l.code.toLowerCase() == query)
          l,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: Column(
        children: [
          if (_languages.length > 10)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchBar(
                hintText: 'Search languages',
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll(0),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          Expanded(
            child: ListView(
              children: [
                if (query.isEmpty)
                  _tile(
                    'Automatic',
                    null,
                    subtitle:
                        'The model decides. Pick a language if it gets '
                        'yours wrong.',
                  ),
                for (final l in matches) _tile(l.name, l.code),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
