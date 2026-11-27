import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/ai_service.dart';

const _navy = Color(0xFF1B2A6B);
const _gold = Color(0xFFE8A020);
const _bg = Color(0xFFF5F6FA);

/// CampusBot: AI chat grounded in live CollegeInside data.
/// Flow: Firestore (live campus data) -> Flutter -> Express API -> Groq LLM -> MongoDB history.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  static const _suggestions = [
    "What's for lunch today?",
    'Any events coming up?',
    'Where is the E Wing?',
    'Which building has the labs?',
  ];

  // Static building info (same data shown in the Campus Guide screen)
  static const _buildings =
      'Design Building: main design and project lab. A Wing: classrooms and faculty cabins. '
      'D Wing: classrooms and labs. H Wing: lecture halls and seminar rooms. '
      'Workshop: mechanical and civil workshop. E Wing: electronics and computer labs. '
      'Canteen: main college canteen.';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final h = await _ai.history(_uid);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(h);
        _loading = false;
      });
      _scrollToEnd();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not reach the AI server. ($e)';
      });
    }
  }

  /// Collects live data from Firestore so the model answers from real campus info.
  Future<String> _buildContext() async {
    final db = FirebaseFirestore.instance;
    final b = StringBuffer('BUILDINGS: $_buildings\n');
    try {
      final mess = await db.collection('mess_menu').doc('today').get();
      final m = mess.data();
      if (m != null) {
        b.writeln('MESS MENU TODAY: lunch: ${m['lunch']} (rating ${m['lunchRating']}); '
            'dinner: ${m['dinner']} (rating ${m['dinnerRating']})');
      }
      final events = await db.collection('events').get();
      for (final d in events.docs) {
        final e = d.data();
        b.writeln('EVENT: ${e['title']} on ${e['date']} at ${e['location']}');
      }
      final ann = await db.collection('announcements').get();
      for (final d in ann.docs) {
        final a = d.data();
        b.writeln('ANNOUNCEMENT: ${a['title']} - ${a['body']}');
      }
      final faculty = await db.collection('faculty').get();
      for (final d in faculty.docs) {
        final f = d.data();
        b.writeln('FACULTY: ${f['name']}, ${f['department']}, cabin ${f['cabin']}, '
            '${f['building']}, email ${f['email']}');
      }
    } catch (_) {
      // If Firestore fails we still answer using the static building info.
    }
    return b.toString();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _sending) return;
    _controller.clear();
    setState(() {
      _sending = true;
      _error = null;
      _messages.add(ChatMessage(id: 'tmp-${_messages.length}', role: 'user', text: text));
    });
    _scrollToEnd();
    try {
      final campusData = await _buildContext();
      final reply = await _ai.ask(_uid, text, campusData);
      if (!mounted) return;
      setState(() => _messages.add(reply));
      // Reload so local ids match the database ids (needed for pin / delete).
      await _loadHistory();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToEnd();
    }
  }

  Future<void> _togglePin(ChatMessage m) async {
    try {
      await _ai.setPinned(m.id, !m.pinned);
      setState(() => m.pinned = !m.pinned);
    } catch (e) {
      _snack('Could not update: $e');
    }
  }

  Future<void> _delete(ChatMessage m) async {
    try {
      await _ai.deleteMessage(m.id);
      setState(() => _messages.remove(m));
    } catch (e) {
      _snack('Could not delete: $e');
    }
  }

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear conversation?'),
        content: const Text('This deletes all your CampusBot messages.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _ai.clear(_uid);
      setState(() => _messages.clear());
    } catch (e) {
      _snack('Could not clear: $e');
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text('CampusBot'),
        actions: [
          IconButton(
            tooltip: 'Clear conversation',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _messages.isEmpty ? null : _clearAll,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildBody()),
          if (_error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.all(10),
              child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontSize: 12)),
            ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: _navy));
    if (_messages.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.smart_toy_outlined, size: 56, color: _navy),
          const SizedBox(height: 12),
          const Text('Ask me about campus',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _navy)),
          const SizedBox(height: 6),
          const Text('Mess menu, events, announcements, buildings and faculty cabins.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: _suggestions
                .map((s) => ActionChip(
                      label: Text(s),
                      backgroundColor: Colors.white,
                      onPressed: () => _send(s),
                    ))
                .toList(),
          ),
        ],
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(14),
      itemCount: _messages.length + (_sending ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == _messages.length) return _typingBubble();
        return _bubble(_messages[i]);
      },
    );
  }

  Widget _bubble(ChatMessage m) {
    final mine = m.role == 'user';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: m.id.startsWith('tmp-') ? null : () => _showActions(m),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
          decoration: BoxDecoration(
            color: mine ? _navy : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: m.pinned ? Border.all(color: _gold, width: 2) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.pinned)
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.push_pin, size: 14, color: _gold),
                ),
              Text(m.text,
                  style: TextStyle(color: mine ? Colors.white : Colors.black87, height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typingBubble() => const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(bottom: 10, left: 6),
          child: SizedBox(
              width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: _navy)),
        ),
      );

  void _showActions(ChatMessage m) {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(m.pinned ? Icons.push_pin_outlined : Icons.push_pin),
            title: Text(m.pinned ? 'Unpin' : 'Pin message'),
            onTap: () {
              Navigator.pop(c);
              _togglePin(m);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete message'),
            onTap: () {
              Navigator.pop(c);
              _delete(m);
            },
          ),
        ]),
      ),
    );
  }

  Widget _buildInput() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                maxLength: 1000,
                decoration: InputDecoration(
                  hintText: 'Ask CampusBot...',
                  counterText: '',
                  filled: true,
                  fillColor: _bg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: _navy,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 18),
                onPressed: _sending ? null : () => _send(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
