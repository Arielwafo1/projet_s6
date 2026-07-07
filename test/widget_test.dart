import 'package:flutter_test/flutter_test.dart';

import 'package:projet_s6/main.dart';

void main() {
  testWidgets('Affiche l\'écran de connexion au démarrage', (WidgetTester tester) async {
    await tester.pumpWidget(const MesNotesApp());

    expect(find.text('Mes Notes'), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Nom d\'utilisateur'), findsNothing);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Inscription'), findsOneWidget);
  });
}
