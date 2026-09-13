import 'package:fetch_data_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows a loading state while stories are fetched', (tester) async {
    await tester.pumpWidget(const PulseApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
