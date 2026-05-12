import 'package:flutter_test/flutter_test.dart';
import 'package:munapay/main.dart';

void main() {
  testWidgets('App should render home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MunaPayApp());
    expect(find.text('MunaPay'), findsOneWidget);
  });
}
