import 'package:flutter_test/flutter_test.dart';
import 'package:city_pulse/app.dart';

void main() {
  testWidgets('City Pulse loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CityPulseApp());

    expect(find.byType(CityPulseApp), findsOneWidget);
  });
}