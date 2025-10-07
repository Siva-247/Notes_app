// notes_page.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Import LoginPage to allow navigation back to it
import 'login_page.dart';
// NOTE: Adjust the import path above if 'login_page.dart' is not in the same directory.

// Access the global Supabase client instance (assuming it's initialized in main.dart)
final supabase = Supabase.instance.client;

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  // Future to hold the result of fetching notes
  late Future<List<Map<String, dynamic>>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _notesFuture = _fetchUserNotes();
  }

  // R - Read Notes (Fetches only the authenticated user's notes due to RLS and type safety)
  Future<List<Map<String, dynamic>>> _fetchUserNotes() async {
    try {
      final response = await supabase
          .from('notes')
          .select('id, title, content, created_at')
          .order('created_at', ascending: false);

      // FIX for 'JsArray dynamic' error: Explicitly check and cast the response.
      if (response is List) {
        return response.cast<Map<String, dynamic>>();
      }
      return [];
    } on PostgrestException catch (e) {
      _showSnackBar('Error loading notes: ${e.message}');
      return [];
    } catch (e) {
      print('Fetch Error: $e');
      _showSnackBar('An unknown data retrieval error occurred.');
      return [];
    }
  }

  // C - Create Note
  Future<void> _createNote(String title, String content) async {
    final userId = supabase.auth.currentUser!.id;
    try {
      // Includes user_id for RLS compliance
      await supabase.from('notes').insert({
        'title': title,
        'content': content,
        'user_id': userId,
      });
      _refreshNotes();
    } on PostgrestException catch (e) {
      _showSnackBar('Error creating note: ${e.message}');
    } catch (e) {
      _showSnackBar('An unexpected error occurred while creating note: $e');
    }
  }

  // U - Update Note
  Future<void> _updateNote(
      String noteId, String newTitle, String newContent) async {
    try {
      await supabase.from('notes').update({
        'title': newTitle,
        'content': newContent,
      }).eq('id', noteId);
      _refreshNotes();
    } on PostgrestException catch (e) {
      _showSnackBar('Error updating note: ${e.message}');
    }
  }

  // D - Delete Note
  Future<void> _deleteNote(String noteId) async {
    try {
      await supabase.from('notes').delete().eq('id', noteId);
      _refreshNotes();
    } on PostgrestException catch (e) {
      _showSnackBar('Error deleting note: ${e.message}');
    }
  }

  void _refreshNotes() {
    setState(() {
      _notesFuture = _fetchUserNotes();
    });
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // ------------------------------------------------------------------
  // UI Methods
  // ------------------------------------------------------------------

  void _showNoteDialog({Map<String, dynamic>? note}) {
    final isEditing = note != null;
    final titleController = TextEditingController(text: note?['title']);
    final contentController = TextEditingController(text: note?['content']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Note' : 'Add New Note'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize
                .min, // FIX: Corrected typo (removed redundant MainAxisSize.)
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                    labelText: 'Content', border: OutlineInputBorder()),
                maxLines: 5,
                keyboardType: TextInputType.multiline,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty) {
                _showSnackBar('Title cannot be empty.');
                return;
              }
              if (isEditing) {
                _updateNote(
                  note!['id'],
                  titleController.text,
                  contentController.text,
                );
              } else {
                _createNote(
                  titleController.text,
                  contentController.text,
                );
              }
              Navigator.of(context).pop();
            },
            child: Text(isEditing ? 'Save Changes' : 'Create Note'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Private Notes 📝",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Sign Out Button
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Sign Out',
            onPressed: () async {
              await supabase.auth.signOut();

              // CRITICAL NAVIGATION FIX: Force navigation back to the Login Page
              // and remove all other pages from the navigation stack. (FIXED: Removed const)
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LoginPage()),
                  (Route<dynamic> route) => false,
                );
              }
            },
          ),
        ],
      ),
      // Attractive light blue background
      backgroundColor: Colors.lightBlue.shade50,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Fatal Error: ${snapshot.error}'));
          }

          final notes = snapshot.data ?? [];

          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.note_add, size: 80, color: Colors.indigo),
                  const SizedBox(height: 16),
                  const Text("You have no notes yet.",
                      style: TextStyle(fontSize: 18)),
                  const Text("Tap the '+' button to add your first note.",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),

                  // Leading Icon: Clear note symbol
                  leading: const Icon(
                    Icons.sticky_note_2_outlined,
                    color: Colors.indigo,
                    size: 30,
                  ),

                  title: Text(
                    note['title'] ?? 'Untitled Note',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    note['content'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  onTap: () => _showNoteDialog(note: note),

                  // Trailing Icons: Visually distinct Edit and Delete
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit Option (Icon and standard blue color)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showNoteDialog(note: note),
                        tooltip: 'Edit Note',
                      ),
                      // Delete Option (Icon and standard red color)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteNote(note['id']),
                        tooltip: 'Delete Note',
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteDialog(),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        tooltip: 'Add New Note',
        child: const Icon(Icons.add),
      ),
    );
  }
}
