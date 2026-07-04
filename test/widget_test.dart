import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:guess_the_country/main.dart';

void main() {
  testWidgets('home screen renders the start button', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    expect(find.text('Guess the Country'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);
  });
}
