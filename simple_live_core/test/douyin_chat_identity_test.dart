import 'package:fixnum/fixnum.dart';
import 'package:simple_live_core/simple_live_core.dart';
import 'package:simple_live_core/src/danmaku/proto/douyin.pb.dart';
import 'package:test/test.dart';

void main() {
  const longId = '1234567890123456789';

  LiveMessage unpack(ChatMessage chat) {
    final danmaku = DouyinDanmaku(refreshEmoji: false);
    final message = danmaku.unPackWebcastChatMessage(chat.writeToBuffer());
    expect(message, isNotNull);
    return message!;
  }

  test('keeps the Douyin sender identity that the chat protobuf actually sets',
      () {
    final preferred = unpack(
      ChatMessage()
        ..content = 'hello'
        ..user = (User()
          ..idStr = longId
          ..id = Int64(15564)
          ..shortId = Int64(999)
          ..nickName = '狐狸'
          ..displayId = ' fox123 '
          ..secUid = 'MS4wLjABAAAA'),
    );
    expect(preferred.userId, longId);
    expect(preferred.userId, isNot('15564'));
    expect(preferred.userId, isNot('999'));
    expect(preferred.displayId, 'fox123');
    expect(preferred.displayId, isNot('999'));
    expect(preferred.secUid, 'MS4wLjABAAAA');
    expect(preferred.userName, '狐狸');
    expect(preferred.message, 'hello');

    final fromId = unpack(
      ChatMessage()
        ..content = 'id-only'
        ..user = (User()
          ..id = Int64.parseInt(longId)
          ..nickName = '甲'
          ..shortId = Int64(888)),
    );
    expect(fromId.userId, longId);
    expect(fromId.displayId, isNull);
    expect(fromId.secUid, isNull);
    expect(fromId.userName, '甲');

    final padded = unpack(
      ChatMessage()
        ..content = 'padded'
        ..user = (User()
          ..idStr = '015564'
          ..id = Int64(15564)),
    );
    expect(padded.userId, '015564');

    final fallback = unpack(
      ChatMessage()
        ..content = 'fallback'
        ..user = (User()
          ..idStr = '0'
          ..id = Int64(15564)
          ..displayId = '   '
          ..secUid = ''),
    );
    expect(fallback.userId, '15564');
    expect(fallback.displayId, isNull);
    expect(fallback.secUid, isNull);

    final defaults = unpack(
      ChatMessage()
        ..content = 'defaults'
        ..user = (User()
          ..nickName = '乙'
          ..id = Int64.ZERO
          ..idStr = '0'),
    );
    expect(defaults.userId, isNull);
    expect(defaults.displayId, isNull);
    expect(defaults.secUid, isNull);
    expect(defaults.userName, '乙');

    final missingUser = unpack(ChatMessage()..content = 'no-user');
    expect(missingUser.userId, isNull);
    expect(missingUser.displayId, isNull);
    expect(missingUser.secUid, isNull);
    expect(missingUser.userName, isEmpty);
    expect(missingUser.message, 'no-user');

    final nonDigit = unpack(
      ChatMessage()
        ..content = 'non-digit'
        ..user = (User()
          ..idStr = 'abc123'
          ..id = Int64(15564)),
    );
    expect(nonDigit.userId, '15564');

    final negative = unpack(
      ChatMessage()
        ..content = 'negative'
        ..user = (User()
          ..idStr = '-123'
          ..id = Int64(15564)),
    );
    expect(negative.userId, '15564');

    final allZero = unpack(
      ChatMessage()
        ..content = 'all-zero'
        ..user = (User()
          ..idStr = '000'
          ..id = Int64(15564)),
    );
    expect(allZero.userId, '15564');

    final emptyIdStr = unpack(
      ChatMessage()
        ..content = 'empty-id-str'
        ..user = (User()
          ..idStr = ''
          ..id = Int64(15564)),
    );
    expect(emptyIdStr.userId, '15564');

    final noValidUid = unpack(
      ChatMessage()
        ..content = 'no-valid-uid'
        ..user = (User()
          ..idStr = '000'
          ..id = Int64.ZERO),
    );
    expect(noValidUid.userId, isNull);

    final neitherValid = unpack(
      ChatMessage()
        ..content = 'neither-valid'
        ..user = (User()
          ..idStr = 'abc123'
          ..id = Int64.ZERO),
    );
    expect(neitherValid.userId, isNull);
  });
}
