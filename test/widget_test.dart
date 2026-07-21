import 'package:flutter_test/flutter_test.dart';
import 'package:sarojava_app/main.dart';

void main() {
  testWidgets('송품장 앱 로딩 테스트', (WidgetTester tester) async {
    // SarojavaApp을 실행합니다.
    await tester.pumpWidget(const SarojavaApp());

    // 화면에 '사로자바 복숭아 송품장' 타이틀이 잘 뜨는지 확인합니다.
    expect(find.text('사로자바 복숭아 송품장'), findsOneWidget);
  });
}