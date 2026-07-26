import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aveo_car_ui/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Renders AveoCarApp dashboard cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const AveoCarApp());
    await tester.pump();

    expect(find.text('CHEVROLET AVEO'), findsOneWidget);
    expect(find.text('Gauges'), findsOneWidget);
    expect(find.text('OBD2'), findsOneWidget);
  });
}
