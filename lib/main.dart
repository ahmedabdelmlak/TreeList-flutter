import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/note_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = NoteStorage();
  await storage.init();
  final initialNotes = await storage.loadNotes();
  runApp(MyApp(storage: storage, initialNotes: initialNotes));
}
// Restored data models after accidental patch corruption
class NoteStyle {
  final bool bold;
  final bool italic;
  final bool underline;
  final double fontSize;
  final Color textColor;
  final Color backgroundColor;
  const NoteStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.fontSize = 14.0,
    this.textColor = Colors.black87,
    this.backgroundColor = Colors.transparent,
  });
  NoteStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    double? fontSize,
    Color? textColor,
    Color? backgroundColor,
  }) => NoteStyle(
        bold: bold ?? this.bold,
        italic: italic ?? this.italic,
        underline: underline ?? this.underline,
        fontSize: fontSize ?? this.fontSize,
        textColor: textColor ?? this.textColor,
        backgroundColor: backgroundColor ?? this.backgroundColor,
      );
  TextStyle toTextStyle() => TextStyle(
        fontSize: fontSize,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        decoration: underline ? TextDecoration.underline : TextDecoration.none,
        color: textColor,
        backgroundColor: backgroundColor == Colors.transparent ? null : backgroundColor,
      );
  Map<String, dynamic> toJson() => {
        'bold': bold,
        'italic': italic,
        'underline': underline,
        'fontSize': fontSize,
        'textColor': textColor.value,
        'backgroundColor': backgroundColor.value,
      };
  factory NoteStyle.fromJson(Map<String, dynamic> json) => NoteStyle(
        bold: json['bold'] == true,
        italic: json['italic'] == true,
        underline: json['underline'] == true,
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 14.0,
        textColor: Color(json['textColor'] as int? ?? Colors.black87.value),
        backgroundColor: Color(json['backgroundColor'] as int? ?? Colors.transparent.value),
      );
}

class Note {
  int id;
  String text;
  List<Note> children;
  bool collapsed;
  bool isCodeBlock;
  NoteStyle style;
  Note({
    required this.id,
    this.text = '',
    this.children = const [],
    this.collapsed = false,
    this.isCodeBlock = false,
    this.style = const NoteStyle(),
  });
  Note copyWith({
    int? id,
    String? text,
    List<Note>? children,
    bool? collapsed,
    bool? isCodeBlock,
    NoteStyle? style,
  }) => Note(
        id: id ?? this.id,
        text: text ?? this.text,
        children: children ?? this.children,
        collapsed: collapsed ?? this.collapsed,
        isCodeBlock: isCodeBlock ?? this.isCodeBlock,
        style: style ?? this.style,
      );
  int get wordCount => text.trim().isEmpty
      ? 0
      : text.trim().split(RegExp(r'\s+')).length;
  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'children': children.map((e) => e.toJson()).toList(),
        'collapsed': collapsed,
        'isCodeBlock': isCodeBlock,
        'style': style.toJson(),
      };
  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as int,
        text: json['text'] as String? ?? '',
        children: (json['children'] as List<dynamic>? ?? [])
            .map((e) => Note.fromJson(e as Map<String, dynamic>))
            .toList(),
        collapsed: json['collapsed'] == true,
        isCodeBlock: json['isCodeBlock'] == true,
        style: json['style'] is Map<String, dynamic>
            ? NoteStyle.fromJson(json['style'] as Map<String, dynamic>)
            : const NoteStyle(),
      );
}

class MyApp extends StatelessWidget {
  final NoteStorage storage;
  final List<Note> initialNotes;
  const MyApp({super.key, required this.storage, required this.initialNotes});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        home: HomePage(storage: storage, initialNotes: initialNotes),
      );
}

class HomePage extends StatefulWidget {
  final NoteStorage storage;
  final List<Note> initialNotes;
  const HomePage({super.key, required this.storage, required this.initialNotes});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  int _idCounter = 0;
  bool _hasUnsaved = false;
  String? _customFileName;
  String? _currentFile;
  DateTime? _lastSaved;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchTerm = '';
  Set<int>? _visibleIdsForSearch;
  Timer? _autoSaveTimer;
  int? _pendingFocusNoteId;
  final Map<int, GlobalKey> _noteKeys = {};
  double _indent = 14.0;
  final bool _instantWordSave = true;
  void _openStyleEditor(int id) {
    final n = _findById(id);
    if (n == null) return;
    final current = n.style;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) {
        double fs = current.fontSize;
        bool bold = current.bold;
        bool italic = current.italic;
        bool underline = current.underline;
        Color txt = current.textColor;
        Color bg = current.backgroundColor;
        return StatefulBuilder(builder: (ctx, setLocal) {
          final previewStyle = TextStyle(
            fontSize: fs,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
            decoration: underline ? TextDecoration.underline : TextDecoration.none,
            color: txt,
          );
          final textColors = <Color>[
            Colors.black87,
            Colors.indigo,
            Colors.teal,
            Colors.deepOrange,
            Colors.redAccent,
            Colors.purple,
            Colors.pink,
            Colors.brown,
            Colors.grey.shade800,
          ];
          final bgColors = <Color>[
            Colors.transparent,
            Colors.yellow.shade100,
            Colors.blue.shade50,
            Colors.green.shade50,
            Colors.orange.shade50,
            Colors.pink.shade50,
            Colors.purple.shade50,
          ];
          return FractionallySizedBox(
            heightFactor: 0.85,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 12,
                left: 20,
                right: 20,
                top: 12,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Style Note', style: Theme.of(ctx).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(ctx).dividerColor),
                      ),
                      child: Text(
                        n.text.isEmpty ? 'Sample text' : n.text,
                        style: previewStyle,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(spacing: 16, runSpacing: 16, children: [
                      DropdownButton<double>(
                        value: fs,
                        items: const [12.0,14.0,16.0,18.0,20.0,24.0,28.0]
                            .map((v)=>DropdownMenuItem(value:v,child: Text('${v.toInt()}'))).toList(),
                        onChanged: (v){ if(v!=null) setLocal(()=>fs=v); },
                      ),
                      FilterChip(
                        label: const Text('Bold'),
                        selected: bold,
                        onSelected: (v)=> setLocal(()=> bold = v),
                      ),
                      FilterChip(
                        label: const Text('Italic'),
                        selected: italic,
                        onSelected: (v)=> setLocal(()=> italic = v),
                      ),
                      FilterChip(
                        label: const Text('Underline'),
                        selected: underline,
                        onSelected: (v)=> setLocal(()=> underline = v),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setLocal(() {
                            fs = 14.0;
                            bold = false;
                            italic = false;
                            underline = false;
                            txt = Colors.black87;
                            bg = Colors.transparent;
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ]),
                    const SizedBox(height: 24),
                    Text('Text Color', style: Theme.of(ctx).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final c2 in textColors)
                          _ColorDot(color: c2, selected: txt==c2, onTap: ()=> setLocal(()=> txt = c2)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Background Color', style: Theme.of(ctx).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final b in bgColors)
                          _ColorDot(color: b, border: b==Colors.transparent, selected: bg==b, onTap: ()=> setLocal(()=> bg = b)),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(children: [
                      TextButton(onPressed: ()=> Navigator.pop(ctx), child: const Text('Cancel')),
                      const Spacer(),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            n.style = n.style.copyWith(
                              fontSize: fs,
                              bold: bold,
                              italic: italic,
                              underline: underline,
                              textColor: txt,
                              backgroundColor: bg,
                            );
                            _hasUnsaved = true;
                          });
                          _scheduleAutoSave();
                          Navigator.pop(ctx);
                          _showSnack('Style applied');
                        },
                        child: const Text('Apply'),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }
  // (state fields moved into class above)

  @override
  void initState() {
    super.initState();
    _notes = widget.initialNotes;
    _idCounter = _computeMaxId(_notes) + 1;
  }

  int _computeMaxId(List<Note> list) {
    int max = 0;
    for (final n in list) {
      if (n.id > max) max = n.id;
      final childMax = _computeMaxId(n.children);
      if (childMax > max) max = childMax;
    }
    return max;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(seconds: 2), () async {
      if (_hasUnsaved) {
        await widget.storage.saveNotes(_notes);
        if (mounted) setState(() => _lastSaved = DateTime.now());
        // Maintain snapshot file for documents browser
        await widget.storage.writeSnapshotFile(_notes, customFileName: _customFileName);
      }
    });
  }

  void _markUnsaved() {
    setState(() => _hasUnsaved = true);
    _scheduleAutoSave();
  }

  Note? _findById(int id, [List<Note>? inList]) {
    final list = inList ?? _notes;
    for (final n in list) {
      if (n.id == id) return n;
      final c = _findById(id, n.children);
      if (c != null) return c;
    }
    return null;
  }

  bool _removeById(int id, List<Note> list) {
    for (int i = 0; i < list.length; i++) {
      if (list[i].id == id) {
        list.removeAt(i);
        return true;
      }
      if (_removeById(id, list[i].children)) return true;
    }
    return false;
  }

  int _countNotes(List<Note> list) {
    int c = list.length;
    for (final n in list) c += _countNotes(n.children);
    return c;
  }

  int _countWords(List<Note> list) {
    int c = 0;
    for (final n in list) {
      c += n.wordCount;
      c += _countWords(n.children);
    }
    return c;
  }

  // ----- Actions -----
  void _newFile() {
    if (_notes.isNotEmpty) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Create new file?'),
          content: Text(_hasUnsaved
              ? 'You have unsaved changes. Create new file anyway?'
              : 'This will clear your current notes.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                setState(() {
                  _notes.clear();
                  _idCounter = 1;
                  _customFileName = null;
                  _currentFile = null;
                  _hasUnsaved = false;
                  _lastSaved = null;
                  _visibleIdsForSearch = null;
                  _searchCtrl.clear();
                });
                _showSnack('New file created');
              },
              child: const Text('Create'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() {
      _customFileName = null;
      _currentFile = null;
      _hasUnsaved = false;
      _lastSaved = null;
      _visibleIdsForSearch = null;
      _searchCtrl.clear();
    });
    _showSnack('New file created');
  }

  void _addNote({int? parentId, String text = ''}) {
    final note = Note(id: _idCounter++, text: text, children: []);
    setState(() {
      if (parentId == null) {
        _notes.add(note);
      } else {
        final p = _findById(parentId);
        if (p != null) {
          // Ensure parent expanded so new child is visible
          if (p.collapsed) p.collapsed = false;
          p.children = [...p.children, note];
        }
      }
      _hasUnsaved = true;
      _pendingFocusNoteId = note.id; // request focus after build
    });
    _scheduleAutoSave();
    // After the frame, scroll the new note into view and clear pending focus flag
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _noteKeys[note.id];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(key!.currentContext!,
            duration: const Duration(milliseconds: 300), alignment: 0.1);
      }
      if (mounted) {
        setState(() => _pendingFocusNoteId = null);
      }
    });
  }

  void _deleteNote(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This will delete the note and all its children.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _removeById(id, _notes);
      _hasUnsaved = true;
    });
    _scheduleAutoSave();
  }

  void _toggleCollapse(int id) {
    final n = _findById(id);
    if (n == null) return;
    setState(() {
      n.collapsed = !n.collapsed;
      _hasUnsaved = true;
    });
    _scheduleAutoSave();
  }

  void _sortChildren(int id) {
    final n = _findById(id);
    if (n == null || n.children.isEmpty) {
      _showSnack('No children to sort');
      return;
    }
    setState(() {
      n.children.sort((a, b) =>
          a.text.toLowerCase().compareTo(b.text.toLowerCase()));
      _hasUnsaved = true;
    });
    _scheduleAutoSave();
    _showSnack('Children sorted A–Z');
  }

  void _showToolsMenu(int id) {
    final n = _findById(id);
    if (n == null) return;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Add Child'),
              onTap: () {
                Navigator.pop(c);
                _addNote(parentId: id);
              },
            ),
            ListTile(
              leading: Icon(n.collapsed ? Icons.unfold_more : Icons.unfold_less),
              title: Text(n.collapsed ? 'Expand' : 'Collapse'),
              onTap: () {
                Navigator.pop(c);
                _toggleCollapse(id);
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy Text'),
              onTap: () {
                Navigator.pop(c);
                Clipboard.setData(ClipboardData(text: n.text));
                _showSnack('Copied');
              },
            ),
            if (n.children.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: const Text('Sort Children'),
                onTap: () {
                  Navigator.pop(c);
                  _sortChildren(id);
                },
              ),
            ListTile(
              leading: const Icon(Icons.format_paint),
              title: const Text('Style'),
              onTap: () {
                Navigator.pop(c);
                _openStyleEditor(id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              iconColor: Colors.redAccent,
              textColor: Colors.redAccent,
              onTap: () {
                Navigator.pop(c);
                _deleteNote(id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _moveNote(int id) async {
    final destinations = _availableDestinations(excludeId: id);
    final choice = await showDialog<int?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Move note'),
        content: SizedBox(
          width: 420,
          height: 360,
          child: ListView.builder(
            itemCount: destinations.length,
            itemBuilder: (ctx, i) {
              final d = destinations[i];
              return ListTile(
                leading: Icon(d == null ? Icons.folder_open : Icons.folder),
                title: Text(d == null
                    ? 'Root level'
                    : (_findById(d)!.text.isEmpty
                        ? 'Untitled'
                        : _findById(d)!.text)),
                onTap: () => Navigator.pop(c, d),
              );
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, null),
              child: const Text('Cancel'))
        ],
      ),
    );
    if (choice == null && !destinations.contains(null)) return;
    final movingNode = _findById(id);
    if (movingNode == null) return;
    final moving = _cloneNote(movingNode);
    _removeById(id, _notes);
    setState(() {
      if (choice == null) {
        _notes.add(moving);
      } else {
        final p = _findById(choice);
        if (p != null) {
          p.children = [...p.children, moving];
        } else {
          _notes.add(moving);
        }
      }
      _hasUnsaved = true;
    });
    _scheduleAutoSave();
    _showSnack('Note moved');
  }

  List<int?> _availableDestinations({required int excludeId}) {
    final result = <int?>[null];
    void dfs(List<Note> list) {
      for (final n in list) {
        if (n.id != excludeId && !_isDescendantOf(n.id, excludeId)) {
          result.add(n.id);
          if (n.children.isNotEmpty) dfs(n.children);
        }
      }
    }
    dfs(_notes);
    return result;
  }

  bool _isDescendantOf(int potentialChild, int potentialParent) {
    bool walk(List<Note> list) {
      for (final n in list) {
        if (n.id == potentialChild) return true;
        if (walk(n.children)) return true;
      }
      return false;
    }
    final parent = _findById(potentialParent);
    if (parent == null) return false;
    return walk(parent.children);
  }

  Note _cloneNote(Note n) => Note(
        id: n.id,
        text: n.text,
        children: n.children.map(_cloneNote).toList(),
        collapsed: n.collapsed,
        isCodeBlock: n.isCodeBlock,
        style: n.style,
      );

  // Removed duplicate legacy _openStyleEditor implementation

  void _expandAll([List<Note>? list]) {
    final l = list ?? _notes;
    for (final n in l) {
      n.collapsed = false;
      if (n.children.isNotEmpty) _expandAll(n.children);
    }
    _markUnsaved();
  }

  void _collapseAll([List<Note>? list]) {
    final l = list ?? _notes;
    for (final n in l) {
      n.collapsed = true;
      if (n.children.isNotEmpty) _collapseAll(n.children);
    }
    _markUnsaved();
  }

  void _performSearch() {
    final term = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _searchTerm = term;
      _visibleIdsForSearch = term.isEmpty ? null : _computeVisibleIds(term);
    });
    if (term.isNotEmpty) _showSnack('Search results ready');
  }

  void _showIndentInfo() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Indent width'),
        content: const Text(
          'Use this slider to control the content width by adjusting the indent spacing.\n\n'
          'Range: 1–20 px.\n'
          'Lower value = wider content, higher value = narrower.'
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
        ],
      ),
    );
  }

  Set<int> _computeVisibleIds(String term) {
    final matched = <int>{};
    final visible = <int>{};
    void collect(List<Note> list) {
      for (final n in list) {
        if (n.text.toLowerCase().contains(term)) matched.add(n.id);
        collect(n.children);
      }
    }
    collect(_notes);
    bool includeAncestors(Note n) {
      bool include = matched.contains(n.id);
      for (final c in n.children) {
        include = include || includeAncestors(c);
      }
      if (include) visible.add(n.id);
      return include;
    }
    for (final n in _notes) {
      includeAncestors(n);
    }
    return visible;
  }

  Future<void> _saveNow() async {
    await widget.storage.saveNotes(_notes);
    setState(() {
      _hasUnsaved = false;
      _lastSaved = DateTime.now();
      _currentFile = (_customFileName ?? 'super-list-notes');
    });
    // Also write a snapshot JSON file so it appears in Documents list
    await widget.storage.writeSnapshotFile(_notes, customFileName: _customFileName);
    _showSnack('Saved locally');
  }

  void _editIndent() {
    final ctrl = TextEditingController(text: _indent.toStringAsFixed(1));
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Set width spacing (indent)'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'Enter pixels (1 - 20)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim());
              if (v != null) {
                setState(() => _indent = v.clamp(1.0, 20.0));
              }
              Navigator.pop(c);
            },
            child: const Text('Apply'),
          )
        ],
      ),
    );
  }

  Future<void> _saveImmediately() async {
    await widget.storage.saveNotes(_notes);
    await widget.storage.writeSnapshotFile(_notes, customFileName: _customFileName);
    if (mounted) {
      setState(() {
        _hasUnsaved = false;
        _lastSaved = DateTime.now();
        _currentFile = (_customFileName ?? 'super-list-notes');
      });
    }
  }

  bool _wordCompleted(String before, String after) {
    if (after.length <= before.length) return false;
    // If user added space/newline after a non-space char -> word finished
    if (after.endsWith(' ') || after.endsWith('\n')) {
      final trimmed = after.trimRight();
      if (trimmed.isNotEmpty && trimmed.length < after.length) {
        final lastChar = trimmed[trimmed.length - 1];
        if (lastChar.trim().isNotEmpty) return true;
      }
    }
    return false;
  }

  Future<void> _exportNotes() async {
    final file = await widget.storage.exportNotes(_notes,
        customFileName: _customFileName);
    if (!mounted) return;
    _showSnack(file == null ? 'Export failed' : 'Exported to ${file.path}');
  }

  Future<void> _importNotes() async {
    final imported = await widget.storage.importNotes();
    if (imported.isEmpty) {
      _showSnack('No notes imported');
      return;
    }
    setState(() {
      _notes = imported;
      _hasUnsaved = true;
      _idCounter = _computeMaxId(_notes) + 1;
    });
    _scheduleAutoSave();
    _showSnack('Imported ${_countNotes(_notes)} notes');
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final totalNotes = _countNotes(_notes);
    final totalWords = _countWords(_notes);
    final displayName = (_customFileName ?? _currentFile ?? 'Untitled Document');
    final appBar = AppBar(
      title: GestureDetector(
        onTap: () async {
          final newName =
              await _promptRename(displayName.replaceAll('.json', ''));
          if (newName != null && newName.trim().isNotEmpty) {
            setState(() {
              _customFileName = newName.trim();
              _hasUnsaved = true;
            });
            _scheduleAutoSave();
            _showSnack('Document renamed to: $_customFileName');
          }
        },
        child: Row(children: [
          const Text('📝', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Flexible(child: Text(displayName, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 6),
          Icon(_hasUnsaved ? Icons.brightness_1 : Icons.radio_button_unchecked,
              size: 10)
        ]),
      ),
      actions: [
        IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () async {
              final term = await showSearch<String?>(
                  context: context, delegate: _NoteSearchDelegate(_notes));
              if (term != null && term.isNotEmpty) {
                _searchCtrl.text = term;
                _performSearch();
              }
            }),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'new':
                _newFile();
                break;
              case 'save':
                _saveNow();
                break;
              case 'expand':
                _expandAll();
                break;
              case 'collapse':
                _collapseAll();
                break;
              case 'export':
                _exportNotes();
                break;
              case 'import':
                _importNotes();
                break;
              case 'documents':
                _showDocumentsBrowser();
                break;
              case 'shortcuts':
                _showShortcuts(context);
                break;
            }
          },
          itemBuilder: (ctx) => const [
            PopupMenuItem(value: 'new', child: Text('New File')),
            PopupMenuItem(value: 'save', child: Text('Save')),
            PopupMenuItem(value: 'expand', child: Text('Expand All')),
            PopupMenuItem(value: 'collapse', child: Text('Collapse All')),
            PopupMenuItem(value: 'export', child: Text('Export JSON')),
            PopupMenuItem(value: 'import', child: Text('Import JSON')),
            PopupMenuItem(value: 'documents', child: Text('View Documents')),
            PopupMenuItem(value: 'shortcuts', child: Text('Shortcuts')),
          ],
        ),
      ],
    );
    final listWidget = _notes.isEmpty
        ? const Center(child: _EmptyState())
        : ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: _buildNoteWidgets(_notes, depth: 0),
          );
    final footer = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Theme.of(context).dividerColor))),
      child: Row(children: [
        Expanded(
            child: Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
              Text('$totalNotes note${totalNotes == 1 ? '' : 's'}'),
              Text('$totalWords word${totalWords == 1 ? '' : 's'}'),
              Text(_lastSaved == null
                  ? 'Never saved'
                  : 'Last saved: ${TimeOfDay.fromDateTime(_lastSaved!).format(context)}'),
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'What is this?',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                  icon: const Icon(Icons.view_comfy, size: 18),
                  onPressed: _showIndentInfo,
                ),
                SizedBox(
                  width: 120,
                  child: Slider(
                    value: _indent.clamp(1.0, 20.0),
                    min: 1.0,
                    max: 20.0,
                    divisions: 19,
                    onChanged: (v) => setState(() => _indent = v),
                  ),
                ),
                GestureDetector(
                  onTap: _editIndent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                      border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.4)),
                    ),
                    child: Text(
                      '${_indent.toStringAsFixed(1)}px',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Reset',
                  icon: const Icon(Icons.refresh, size: 18),
                  onPressed: () => setState(() => _indent = 14.0),
                ),
              ])
            ])),
        const SizedBox(width: 8),
        const _StatusDot(),
      ]),
    );
    return Scaffold(
      appBar: appBar,
      body: SafeArea(child: listWidget),
      bottomNavigationBar: footer,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addFab',
        onPressed: () => _addNote(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  List<Widget> _buildNoteWidgets(List<Note> list, {required int depth}) {
    final widgets = <Widget>[];
    for (final n in list) {
      final visible =
          _visibleIdsForSearch == null || _visibleIdsForSearch!.contains(n.id);
      if (!visible) continue;
      final key = _noteKeys.putIfAbsent(n.id, () => GlobalKey());
      widgets.add(_NoteItem(
        key: key,
        note: n,
        depth: depth,
        searchTerm: _searchTerm,
        indent: _indent,
        onToggle: () => _toggleCollapse(n.id),
        onAddChild: () => _addNote(parentId: n.id),
        onDelete: () => _deleteNote(n.id),
        onMove: () => _moveNote(n.id),
        onSortChildren: () => _sortChildren(n.id),
        onStyle: () => _openStyleEditor(n.id),
        onChanged: (txt) {
          final before = n.text;
          setState(() {
            n.text = txt;
            _hasUnsaved = true;
          });
          if (_instantWordSave && _wordCompleted(before, txt)) {
            _saveImmediately();
          } else {
            _scheduleAutoSave();
          }
        },
        shouldFocus: n.id == _pendingFocusNoteId,
        onShowTools: () => _showToolsMenu(n.id),
      ));
      if (!n.collapsed && n.children.isNotEmpty) {
        widgets.addAll(_buildNoteWidgets(n.children, depth: depth + 1));
      }
    }
    return widgets;
  }

  Future<String?> _promptRename(String currentName) {
    final ctrl = TextEditingController(text: currentName);
    return showDialog<String?>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Rename document'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, null), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('Apply')),
        ],
      ),
    );
  }

  void _showShortcuts(BuildContext context) => showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('⌨️ Keyboard Shortcuts'),
          content: const SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('File: New, Save, Export, Import'),
                SizedBox(height: 8),
                Text('Notes: Enter child, long-press actions, swipe to delete'),
                SizedBox(height: 8),
                Text('View: Expand/Collapse All, Dark Mode, Focus Mode'),
              ],
            ),
          ),
          actions: [
            FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Got it!')),
          ],
        ),
      );

  Future<void> _showDocumentsBrowser() async {
    final files = await widget.storage.listLocalJsonDocuments();
    if (!mounted) return;
    if (files.isEmpty) {
      _showSnack('No JSON documents found');
      return;
    }
    // Sort by document name (case-insensitive) for easier browsing
    final filesSorted = [...files]
      ..sort((a, b) => a.uri.pathSegments.last.toLowerCase().compareTo(b.uri.pathSegments.last.toLowerCase()));

    // Maintain a mutable local list that persists across dialog rebuilds
    var localList = [...filesSorted];
    await showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (ctx, setLocal) {
        return AlertDialog(
          title: const Text('Documents'),
          content: SizedBox(
            width: 720,
            height: 560,
            child: localList.isEmpty
                ? const Center(child: Text('No documents'))
                : ListView.separated(
                    itemCount: localList.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final f = localList[i];
                      final name = f.uri.pathSegments.last;
                      DateTime? modified;
                      try { modified = f.lastModifiedSync(); } catch (_) {}
                      final dateStr = modified == null
                          ? ''
                          : '${modified.year}-${modified.month.toString().padLeft(2,'0')}-${modified.day.toString().padLeft(2,'0')} ${modified.hour.toString().padLeft(2,'0')}:${modified.minute.toString().padLeft(2,'0')}';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.description),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  if (dateStr.isNotEmpty)
                                    Text(
                                      dateStr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () async {
                                final loaded = await widget.storage.loadNotesFromFile(f);
                                if (loaded.isEmpty) {
                                  _showSnack('Failed to load $name');
                                  return;
                                }
                                setState(() {
                                  _notes = loaded;
                                  _idCounter = _computeMaxId(_notes) + 1;
                                  _hasUnsaved = true;
                                  _customFileName = name.replaceAll('.json','');
                                });
                                _scheduleAutoSave();
                                Navigator.pop(c);
                                _showSnack('Loaded $name');
                              },
                              child: const Text('Load'),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () async {
                                final ctrl = TextEditingController();
                                bool matches = false;
                                final baseName = name.toLowerCase().endsWith('.json')
                                    ? name.substring(0, name.length - 5)
                                    : name;
                                await showDialog(
                                  context: context,
                                  builder: (dc) => StatefulBuilder(
                                    builder: (ctx2, setInner) => AlertDialog(
                                      title: const Text('Delete document?'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Type the document name to confirm deletion.'),
                                          const SizedBox(height: 8),
                                          SelectableText(baseName, style: const TextStyle(fontFamily: 'monospace')),
                                          const SizedBox(height: 12),
                                          TextField(
                                            controller: ctrl,
                                            autofocus: true,
                                            decoration: const InputDecoration(
                                              labelText: 'Document name',
                                              hintText: 'Exact match required',
                                            ),
                                            onChanged: (_) => setInner(() => matches = ctrl.text.trim() == baseName),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Cancel')),
                                        FilledButton(
                                          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                                          onPressed: matches ? () async {
                                            try {
                                              await f.delete();
                                              Navigator.pop(dc);
                                              setLocal(() {
                                                if (i >= 0 && i < localList.length) {
                                                  localList.removeAt(i);
                                                }
                                              });
                                              if (mounted) _showSnack('Deleted $name');
                                            } catch (_) {
                                              Navigator.pop(dc);
                                              if (mounted) _showSnack('Failed to delete $name');
                                            }
                                          } : null,
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
          ],
        );
      }),
    );
  }
}

// ===== Note Item =====
class _NoteItem extends StatefulWidget {
  const _NoteItem({
    super.key,
    required this.note,
    required this.depth,
    required this.searchTerm,
    required this.indent,
    required this.onToggle,
    required this.onAddChild,
    required this.onDelete,
    required this.onMove,
    required this.onSortChildren,
    required this.onStyle,
    required this.onChanged,
    required this.shouldFocus,
    required this.onShowTools,
  });
  final Note note;
  final int depth;
  final String searchTerm;
  final double indent;
  final VoidCallback onToggle;
  final VoidCallback onAddChild;
  final VoidCallback onDelete;
  final VoidCallback onMove;
  final VoidCallback onSortChildren;
  final VoidCallback onStyle;
  final ValueChanged<String> onChanged;
  final bool shouldFocus;
  final VoidCallback onShowTools;
  @override
  State<_NoteItem> createState() => _NoteItemState();
}

class _NoteItemState extends State<_NoteItem> {
  late final TextEditingController _ctrl;
  late final FocusNode _focusNode;
  late final ScrollController _textScrollCtrl;
  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.note.text);
    _focusNode = FocusNode();
    _textScrollCtrl = ScrollController();
    _focusNode.addListener(() {
      if (!mounted) return;
      // Rebuild to switch preview/edit mode
      setState(() {});
      // On blur, reset scroll so preview shows from the start
      if (!_focusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_textScrollCtrl.hasClients) {
            try { _textScrollCtrl.jumpTo(0); } catch (_) {}
          }
        });
      }
    });
    if (widget.shouldFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
          _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
        }
      });
    }
  }
  @override
  void didUpdateWidget(covariant _NoteItem old) {
    super.didUpdateWidget(old);
    if (old.note.text != widget.note.text) _ctrl.text = widget.note.text;
    if (widget.shouldFocus && !old.shouldFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
          _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
        }
      });
    }
  }
  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    _textScrollCtrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final n = widget.note;
    // Focus state is read inside the LayoutBuilder for dynamic behavior
    final hasChildren = n.children.isNotEmpty;
    final toggleIcon = hasChildren
        ? (n.collapsed ? Icons.chevron_right : Icons.expand_more)
        : Icons.insert_drive_file;
    final indent = widget.indent;
    // We'll build the editor dynamically based on overflow using LayoutBuilder below.
    return Padding(
      padding: EdgeInsets.only(
        left: (widget.depth * indent),
        bottom: 10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Dismissible(
          key: ValueKey('dismiss_${n.id}'),
          direction: DismissDirection.startToEnd,
          confirmDismiss: (direction) async {
            widget.onShowTools();
            return false;
          },
          background: Container(
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.build, color: Colors.white),
                SizedBox(width: 8),
                Text('Tools', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          child: GestureDetector(
            onLongPress: null,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: n.style.backgroundColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Theme.of(context).dividerColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    IconButton(
                      tooltip: hasChildren ? (n.collapsed ? 'Expand' : 'Collapse') : 'Leaf',
                      onPressed: hasChildren ? widget.onToggle : null,
                      icon: Icon(toggleIcon, size: 20),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (ctx, constraints) {
                            final baseStyle = n.style.toTextStyle();
                          final text = _ctrl.text;
                          final tp = TextPainter(
                            text: TextSpan(text: text, style: baseStyle),
                            maxLines: 1,
                            textDirection: Directionality.of(ctx),
                          )..layout(maxWidth: double.infinity);
                          // Approximate padding inside the field so measurement is fair
                          final available = constraints.maxWidth - 20.0;
                          final overflow = tp.size.width > available;
                          final shouldExpand = _focusNode.hasFocus && overflow;

                          if (widget.searchTerm.isNotEmpty && !_focusNode.hasFocus) {
                            final hlKey = ValueKey(
                                'hl_${n.id}_${n.style.fontSize}_${n.style.bold}_${n.style.italic}_${n.style.underline}_${n.style.textColor.value}_${n.style.backgroundColor.value}');
                            return _HighlightedTextField(
                              key: hlKey,
                              controller: _ctrl,
                              onChanged: widget.onChanged,
                              onSubmitted: (v) => widget.onAddChild(),
                              isCodeBlock: n.isCodeBlock,
                              style: baseStyle,
                              highlight: widget.searchTerm,
                              focusNode: _focusNode,
                              zoom: 1.0,
                              maxLines: 1,
                            );
                          }

                          final tfKey = ValueKey(
                              'tf_${n.id}_${n.style.fontSize}_${n.style.bold}_${n.style.italic}_${n.style.underline}_${n.style.textColor.value}_${n.style.backgroundColor.value}');
                          return TextField(
                            key: tfKey,
                            controller: _ctrl,
                            onChanged: widget.onChanged,
                            onSubmitted: (v) {
                              if (!shouldExpand) widget.onAddChild();
                            },
                            minLines: 1,
                            maxLines: shouldExpand ? 6 : 1,
                            keyboardType: shouldExpand ? TextInputType.multiline : TextInputType.text,
                            textInputAction: shouldExpand ? TextInputAction.newline : TextInputAction.done,
                            style: baseStyle,
                            decoration: const InputDecoration(
                              isDense: true,
                              border: OutlineInputBorder(),
                              hintText: 'Note... (Enter = child)',
                            ),
                            focusNode: _focusNode,
                            scrollController: _textScrollCtrl,
                          );
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add child',
                      onPressed: widget.onAddChild,
                      icon: const Icon(Icons.subdirectory_arrow_right, size: 20),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  // Actions sheet removed per user request.
}

// ===== Search / Highlight =====
class _HighlightedTextField extends StatelessWidget {
  const _HighlightedTextField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.isCodeBlock,
    required this.style,
    required this.highlight,
    this.focusNode,
    this.zoom = 1.0,
    required this.maxLines,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool isCodeBlock;
  final TextStyle style;
  final String highlight;
  final FocusNode? focusNode;
  final double zoom;
  final int maxLines;
  @override
  Widget build(BuildContext context) {
    final lower = highlight.toLowerCase();
    final text = controller.text;
    final spans = <TextSpan>[];
    if (lower.isEmpty) {
      spans.add(TextSpan(text: text));
    } else {
      int idx = 0;
      while (idx < text.length) {
        final next = text.toLowerCase().indexOf(lower, idx);
        if (next < 0) {
          spans.add(TextSpan(text: text.substring(idx)));
          break;
        }
        if (next > idx) {
          spans.add(TextSpan(text: text.substring(idx, next)));
        }
        spans.add(TextSpan(
          text: text.substring(next, next + lower.length),
          style: const TextStyle(
              backgroundColor: Colors.yellow, fontWeight: FontWeight.w600),
        ));
        idx = next + lower.length;
      }
    }
    final textField = TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      maxLines: maxLines,
        style: style,
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          hintText: 'Enter note... (Enter to add child)',
          contentPadding: EdgeInsets.symmetric(horizontal: 10 * zoom, vertical: 8 * zoom),
        ),
        cursorColor: Colors.transparent,
        focusNode: focusNode,
      );
    return Stack(children: [
      textField,
      Positioned.fill(
        child: IgnorePointer(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * zoom, vertical: 10 * zoom),
            child: RichText(text: TextSpan(style: style, children: spans)),
          ),
        ),
      ),
    ]);
  }
}

class _NoteSearchDelegate extends SearchDelegate<String?> {
  _NoteSearchDelegate(this.rootNotes);
  final List<Note> rootNotes;
  List<Note> _flatten(List<Note> list) {
    final out = <Note>[];
    void walk(List<Note> l) {
      for (final n in l) {
        out.add(n);
        if (n.children.isNotEmpty) walk(n.children);
      }
    }
    walk(list);
    return out;
  }
  List<Note> get allNotes => _flatten(rootNotes);
  @override
  Widget buildSuggestions(BuildContext context) {
    final q = query.trim().toLowerCase();
    final matches = q.isEmpty
        ? const <Note>[]
        : allNotes.where((n) => n.text.toLowerCase().contains(q)).take(10).toList();
    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (ctx, i) {
        final n = matches[i];
        return ListTile(
          leading: const Icon(Icons.note),
          title: Text(n.text.isEmpty ? 'Untitled' : n.text,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => close(context, n.text),
        );
      },
    );
  }
  @override
  Widget buildResults(BuildContext context) {
    final q = query.trim().toLowerCase();
    final matches =
        allNotes.where((n) => n.text.toLowerCase().contains(q)).toList();
    if (matches.isEmpty) return const Center(child: Text('No results'));
    return ListView(
      children: matches
          .map((n) => ListTile(
              title: Text(n.text.isEmpty ? 'Untitled' : n.text),
              onTap: () => close(context, n.text)))
          .toList(),
    );
  }
  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear))
      ];
  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(onPressed: () => close(context, null), icon: const Icon(Icons.arrow_back));
}

// ===== Supporting =====
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.onTap,
    this.selected = false,
    this.border = false,
  });
  final Color color;
  final VoidCallback onTap;
  final bool selected;
  final bool border;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: EdgeInsets.all(selected ? 4 : 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : (border ? Theme.of(context).dividerColor : Colors.transparent),
              width: selected ? 4 : 2,
            ),
          ),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
        ),
      );
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
                color: Colors.green, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text('●', style: TextStyle(color: Colors.green.shade400)),
      ]);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SizedBox(height: 40),
            Text('No notes yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('Tap "Add" to create your first note'),
            SizedBox(height: 40),
          ],
        ),
      );
}
