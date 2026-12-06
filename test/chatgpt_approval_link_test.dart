import 'package:easy_english/features/profile/presentation/widgets/chatgpt_approval_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const code = 'abcdEFGH_1234567890-abcd';
  const link = 'easyenglish://link/chatgpt';

  test('reads the one-time code from the app link', () {
    expect(chatGptApprovalCode(Uri.parse('$link?code=$code')), code);
  });

  test('rejects malformed and unrelated links', () {
    for (final value in [
      'https://link/chatgpt?code=$code',
      'easyenglish://other/chatgpt?code=$code',
      'easyenglish://link/other?code=$code',
      '$link?code=short',
      '$link?code=$code&code=$code',
      '$link?code=$code&other=1',
      '$link?code=$code#fragment',
    ]) {
      expect(chatGptApprovalCode(Uri.parse(value)), isNull, reason: value);
    }
  });
}
