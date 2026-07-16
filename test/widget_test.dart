import 'package:flutter_test/flutter_test.dart';

import 'package:fundedx_admin/main.dart';

void main() {
  testWidgets('Admin login screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminApp());

    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
