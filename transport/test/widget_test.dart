import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:transport/Controller/transport.dart';
import 'package:transport/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => transport(),
        child: const MyApp(),
      ),
    );
  });
}