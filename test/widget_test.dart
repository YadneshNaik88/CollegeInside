import 'package:flutter_test/flutter_test.dart';
import 'package:college_inside/services/ai_service.dart';

void main() {
  test('ChatMessage parses server JSON', () {
    final m = ChatMessage.fromJson({
      '_id': 'abc123',
      'role': 'assistant',
      'text': 'Lunch is dal rice.',
      'pinned': true,
    });
    expect(m.id, 'abc123');
    expect(m.role, 'assistant');
    expect(m.pinned, true);
  });
}
