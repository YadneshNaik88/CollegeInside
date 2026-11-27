import 'dart:convert';
import 'package:http/http.dart' as http;

/// Talks to the Node/Express AI server (see /server).
/// Override at build time:  flutter run --dart-define=AI_SERVER_URL=https://your-app.onrender.com
/// Android emulator needs http://10.0.2.2:3000 instead of localhost.
const String kAiServerUrl =
    String.fromEnvironment('AI_SERVER_URL', defaultValue: 'http://localhost:3000');

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String text;
  bool pinned;

  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.pinned = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['_id'].toString(),
        role: j['role'] as String,
        text: j['text'] as String,
        pinned: j['pinned'] == true,
      );
}

class AiService {
  final String baseUrl;
  AiService({this.baseUrl = kAiServerUrl});

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  String _errorFrom(http.Response r) {
    try {
      return (jsonDecode(r.body)['error'] ?? 'Server error ${r.statusCode}').toString();
    } catch (_) {
      return 'Server error ${r.statusCode}';
    }
  }

  // READ
  Future<List<ChatMessage>> history(String userId) async {
    final r = await http.get(Uri.parse('$baseUrl/api/chat/$userId'));
    if (r.statusCode != 200) throw Exception(_errorFrom(r));
    return (jsonDecode(r.body) as List)
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // CREATE (asks the AI; server stores question + answer)
  Future<ChatMessage> ask(String userId, String message, String context) async {
    final r = await http.post(
      Uri.parse('$baseUrl/api/chat'),
      headers: _headers,
      body: jsonEncode({'userId': userId, 'message': message, 'context': context}),
    );
    if (r.statusCode != 201) throw Exception(_errorFrom(r));
    return ChatMessage.fromJson(
        jsonDecode(r.body)['message'] as Map<String, dynamic>);
  }

  // UPDATE (pin / unpin)
  Future<void> setPinned(String id, bool pinned) async {
    final r = await http.put(
      Uri.parse('$baseUrl/api/chat/message/$id'),
      headers: _headers,
      body: jsonEncode({'pinned': pinned}),
    );
    if (r.statusCode != 200) throw Exception(_errorFrom(r));
  }

  // DELETE one
  Future<void> deleteMessage(String id) async {
    final r = await http.delete(Uri.parse('$baseUrl/api/chat/message/$id'));
    if (r.statusCode != 200) throw Exception(_errorFrom(r));
  }

  // DELETE all
  Future<void> clear(String userId) async {
    final r = await http.delete(Uri.parse('$baseUrl/api/chat/$userId'));
    if (r.statusCode != 200) throw Exception(_errorFrom(r));
  }
}
