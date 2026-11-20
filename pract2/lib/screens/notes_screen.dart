import 'package:flutter/material.dart';

class Note {
  String text;
  bool isImportant;

  Note({required this.text, this.isImportant = false});
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Note> _notes = [];
  int? _editingIndex;

  void _saveNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (_editingIndex == null) {
        _notes.add(Note(text: text));
      } else {
        _notes[_editingIndex!].text = text;
        _editingIndex = null;
      }
      _controller.clear();
    });
  }

  void _deleteNote(int index) {
    final note = _notes[index];
    setState(() {
      _notes.removeAt(index);
      if (_editingIndex == index) {
        _editingIndex = null;
        _controller.clear();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Заметка удалена'),
        action: SnackBarAction(
          label: 'Отменить',
          onPressed: () {
            setState(() {
              _notes.insert(index.clamp(0, _notes.length), note);
            });
          },
        ),
      ),
    );
  }

  void _editNote(int index) {
    setState(() {
      _controller.text = _notes[index].text;
      _editingIndex = index;
    });
  }

  void _viewNote(Note note) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Expanded(child: Text('Заметка')),
            if (note.isImportant) const Text('⭐️', style: TextStyle(fontSize: 20)),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(note.text, style: const TextStyle(fontSize: 16)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _toggleImportant(Note note) {
    setState(() => note.isImportant = !note.isImportant);
  }

  void _resetImportant(Note note) {
    if (!note.isImportant) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заметка и так обычная')),
      );
      return;
    }
    setState(() => note.isImportant = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Заметка больше не важная')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Заметки'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Введите текст заметки...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(_editingIndex == null ? 'Сохранить' : 'Обновить'),
              ),
            ),
            const SizedBox(height: 16),
            if (_notes.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Нажмите — просмотр • 2× — важная • долгое — редактировать • свайп ← удалить • свайп → снять важность',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
              ),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(
                      child: Text(
                        'Пока нет заметок',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        return Dismissible(
                          key: ObjectKey(note),
                          background: Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.only(bottom: 10),
                            child: const Row(
                              children: [
                                Icon(Icons.undo, color: Colors.white),
                                SizedBox(width: 8),
                                Text('Снять важность',
                                    style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          secondaryBackground: Container(
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.only(bottom: 10),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('Удалить',
                                    style: TextStyle(color: Colors.white)),
                                SizedBox(width: 8),
                                Icon(Icons.delete, color: Colors.white),
                              ],
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            if (direction == DismissDirection.startToEnd) {
                              _resetImportant(note);
                              return false;
                            }
                            return true;
                          },
                          onDismissed: (_) => _deleteNote(index),
                          child: GestureDetector(
                            onTap: () => _viewNote(note),
                            onDoubleTap: () => _toggleImportant(note),
                            onLongPress: () => _editNote(index),
                            child: Card(
                              color: note.isImportant ? Colors.amber.shade100 : null,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                title: Text(note.text),
                                subtitle: note.isImportant
                                    ? const Text(
                                        '⭐️ Важная заметка',
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.orange),
                                      )
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.indigo),
                                      onPressed: () => _editNote(index),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () => _deleteNote(index),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}