import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import 'package:wholesale_price_finder/app.dart' show LocaleProvider;
import 'package:wholesale_price_finder/screens/home_screen.dart';
import 'package:wholesale_price_finder/providers/auth_provider.dart';
import 'package:wholesale_price_finder/providers/product_search_provider.dart';
import 'package:wholesale_price_finder/providers/wholesaler_list_provider.dart';
import 'package:wholesale_price_finder/providers/add_wholesaler_provider.dart';
import 'package:wholesale_price_finder/services/firestore_service.dart';
import 'package:wholesale_price_finder/models/product.dart';
import 'package:wholesale_price_finder/models/price.dart';
import 'package:wholesale_price_finder/models/wholesaler.dart';

class MockFirebaseAuth extends Fake implements FirebaseAuth {
  @override
  Stream<User?> authStateChanges() => Stream.value(null);
}

class MockFirestoreService extends Fake implements FirestoreService {
  @override
  Stream<List<Product>> streamProducts() => Stream.value([]);

  @override
  Stream<List<Price>> streamAllPrices() => Stream.value([]);

  @override
  void setMockData({
    required List<Product> products,
    required List<Wholesaler> wholesalers,
    required List<Price> prices,
  }) {}
}

void main() {
  Widget createTestWidget(Widget child) {
    final mockAuth = MockFirebaseAuth();
    final mockFirestore = MockFirestoreService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(auth: mockAuth, firestoreService: mockFirestore)),
        ChangeNotifierProvider(create: (_) => ProductSearchProvider(firestoreService: mockFirestore)),
        ChangeNotifierProvider(create: (_) => WholesalerListProvider(firestoreService: mockFirestore)),
        ChangeNotifierProvider(create: (_) => AddWholesalerProvider(firestoreService: mockFirestore)),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp(
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('gu'),
            ],
            home: child,
          );
        },
      ),
    );
  }

  testWidgets('HomeScreen loads and displays search input field', (WidgetTester tester) async {
    // Pump HomeScreen with providers
    await tester.pumpWidget(createTestWidget(const HomeScreen()));
    await tester.pumpAndSettle();

    // Verify search hint text or search text field is present
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byIcon(Icons.search), findsNWidgets(2));
    
    expect(find.text('Search in thousands products'), findsWidgets);
  });
}
