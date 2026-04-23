import 'package:flutter_test/flutter_test.dart';

import 'package:pose_camera_mobile/app/app.dart';

void main() {
  testWidgets('renders camera entry shell', (WidgetTester tester) async {
    await tester.pumpWidget(const PoseDuckApp());

    expect(find.text('Pose Library'), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
  });
}
