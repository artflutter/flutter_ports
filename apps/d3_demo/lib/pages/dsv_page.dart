// Original code, not ported from D3: the interactive DSV playground.

import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:material_ui/material_ui.dart';

/// Editable DSV parsing, inferred values and round-trip formatting.
class const DsvDemoPage({super.key}) extends StatefulWidget {
  /// Creates the DSV playground.
  this;

  @override
  State<DsvDemoPage> createState() => _DsvDemoPageState();
}

class _DsvDemoPageState() extends State<DsvDemoPage> {
  static const _presets = <String, List<List<String>>>{
    'People': [
      ['name', 'age', 'active', 'joined'],
      ['Ada Lovelace', '36', 'true', '1843-01-01'],
      ['Grace Hopper', '85', 'false', '1952-05-01'],
      ['Katherine Johnson', '101', 'true', '1962-02-20'],
    ],
    'Quotes & newlines': [
      ['name', 'note', 'amount'],
      ['Doe, Jane', 'She said "hello"', '12.50'],
      ['José', 'First line\nSecond line', '-4.2'],
      ['東京', 'comma, tab\tand | pipe', '1e4'],
    ],
    'Inferred types': [
      ['empty', 'boolean', 'number', 'date', 'string'],
      ['', 'true', '4.2', '2026-11-29', 'hello'],
      [' ', 'false', 'NaN', '2026-11-29T12:34:56Z', '  kept  '],
      ['', 'TRUE', '0xFF', '2026-13-01', '1,000'],
    ],
  };
  late final TextEditingController _input = TextEditingController(
    text: csvFormatRows(_presets['People']!),
  );
  String _delimiter = ',';
  String _preset = 'People';
  bool _infer = true;
  bool _inputEdited = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _loadPreset(String preset) {
    setState(() {
      _preset = preset;
      _inputEdited = false;
      _input.text = dsvFormat(_delimiter).formatRows(_presets[preset]!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final codec = dsvFormat(_delimiter);
    final table = codec.parse(_input.text);
    final typed = _infer ? table.map(autoType).toList() : null;
    final output = codec.format(typed ?? table, table.columns);
    final theme = Theme.of(context);
    return ListView(
      key: const ValueKey('dsv.playground'),
      padding: const EdgeInsets.all(24),
      children: [
        Text('DSV playground', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Edit CSV, TSV or a custom-delimited table. Explore inferred '
          'cell types and the formatted result as you type.',
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String>(
              key: const ValueKey('dsv.preset'),
              value: _preset,
              items: [
                for (final name in _presets.keys)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (value) {
                if (value != null) _loadPreset(value);
              },
            ),
            DropdownButton<String>(
              key: const ValueKey('dsv.delimiter'),
              value: _delimiter,
              items: [
                for (final (value, label) in [
                  (',', 'CSV — comma'),
                  ('\t', 'TSV — tab'),
                  (';', 'Semicolon'),
                  ('|', 'Pipe'),
                ])
                  DropdownMenuItem(value: value, child: Text(label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _delimiter = value;
                  if (!_inputEdited) {
                    _input.text = dsvFormat(value)
                        .formatRows(_presets[_preset]!);
                  }
                });
              },
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  key: const ValueKey('dsv.autoType'),
                  value: _infer,
                  onChanged: (v) => setState(() => _infer = v),
                ),
                const Text('autoType'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('dsv.input'),
          controller: _input,
          minLines: 5,
          maxLines: 12,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: const InputDecoration(
            labelText: 'Input',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() => _inputEdited = true),
        ),
        const SizedBox(height: 24),
        Text(
          '${table.length} rows · ${table.columns.length} columns',
          key: const ValueKey('dsv.count'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (table.columns.isEmpty)
          const Text('Enter a header row to start.')
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              key: const ValueKey('dsv.table'),
              columns: [
                for (final column in table.columns)
                  DataColumn(
                    label: Text(column.isEmpty ? '(empty header)' : column),
                  ),
              ],
              rows: [
                for (var i = 0; i < table.length && i < 200; i++)
                  DataRow(
                    cells: [
                      for (final column in table.columns)
                        DataCell(
                          _cell(
                            context,
                            typed?[i][column] ?? DsvString(table[i][column]!),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        if (table.length > 200)
          const Text(
            'Showing the first 200 rows. The output includes every row.',
          ),
        const SizedBox(height: 24),
        Text('Round-trip output', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SelectableText(
          output,
          key: const ValueKey('dsv.output'),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, DsvValue value) {
    final (label, color) = switch (value) {
      DsvNull() => ('null', Colors.grey),
      DsvBool() => ('bool', Colors.purple),
      DsvNumber() => ('number', Colors.blue),
      DsvDate() => ('date', Colors.teal),
      DsvString() => ('string', Colors.orange),
    };
    final text = switch (value) {
      DsvString(:final value) => value,
      DsvNull() => '∅',
      _ => csvFormatValue(value),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        if (_infer) ...[
          const SizedBox(width: 8),
          Chip(
            label: Text(label),
            backgroundColor: color.withValues(alpha: 0.15),
            side: BorderSide(color: color.withValues(alpha: 0.5)),
          ),
        ],
      ],
    );
  }
}
