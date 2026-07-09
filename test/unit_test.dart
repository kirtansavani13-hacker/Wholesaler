import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mockito/mockito.dart';
import 'package:wholesale_price_finder/models/product.dart';
import 'package:wholesale_price_finder/models/wholesaler.dart';
import 'package:wholesale_price_finder/models/price.dart';
import 'package:wholesale_price_finder/utils/distance_util.dart';
import 'package:wholesale_price_finder/utils/format_util.dart';

class FakeDocumentReference extends Fake implements DocumentReference<Map<String, dynamic>> {
  @override
  final String path;
  FakeDocumentReference(this.path);

  @override
  String get id => path.split('/').last;
}

void main() {
  group('DistanceUtil Tests', () {
    test('calculateDistanceInKm returns correct distances', () {
      // Coordinates for Rajkot and Ahmedabad
      final double rajkotLat = 22.3072;
      final double rajkotLng = 70.8022;
      final double ahmedabadLat = 23.0225;
      final double ahmedabadLng = 72.5714;

      final dist = DistanceUtil.calculateDistanceInKm(
        rajkotLat,
        rajkotLng,
        ahmedabadLat,
        ahmedabadLng,
      );

      // Distance should be around 190 - 200 km
      expect(dist, greaterThan(180));
      expect(dist, lessThan(210));
    });
  });

  group('FormatUtil Tests', () {
    test('formatPrice formats INR properly', () {
      expect(FormatUtil.formatPrice(100), equals('₹100'));
      expect(FormatUtil.formatPrice(1250.50), equals('₹1,250.50'));
    });

    test('formatDistance formats strings properly', () {
      expect(FormatUtil.formatDistance(1.234), equals('1.2 km'));
      expect(FormatUtil.formatDistance(0.045), equals('45 m'));
    });
  });

  group('Model Serialization Tests', () {
    test('Product model parses successfully', () {
      final product = Product(id: 'p1', name: 'Wheat', description: 'Premium Sharbati');
      final data = product.toFirestore();
      
      expect(data['name'], equals('Wheat'));
      expect(data['description'], equals('Premium Sharbati'));
    });

    test('Wholesaler model deserializes successfully', () {
      final now = DateTime.now();
      final wholesaler = Wholesaler(
        id: 'w1',
        name: 'Super Wholesalers',
        phone: '9876543210',
        email: 'info@super.com',
        address: '10 Main Road, Rajkot',
        location: const GeoPoint(22.3072, 70.8022),
        createdAt: now,
        updatedAt: now,
      );

      final data = wholesaler.toFirestore();
      expect(data['name'], equals('Super Wholesalers'));
      expect(data['phone'], equals('9876543210'));
      expect(data['address'], equals('10 Main Road, Rajkot'));
      expect(data['location'], equals(const GeoPoint(22.3072, 70.8022)));
    });
  });

  group('Price List Sorting Simulations', () {
    test('Prices list sorts correctly by value', () {
      final prices = [
        Price(
          id: '1',
          wholesalerRef: FakeDocumentReference('wholesalers/w1'),
          productRef: FakeDocumentReference('products/p1'),
          price: 250.0,
          unit: 'kg',
          lastUpdated: DateTime.now(),
        ),
        Price(
          id: '2',
          wholesalerRef: FakeDocumentReference('wholesalers/w2'),
          productRef: FakeDocumentReference('products/p1'),
          price: 150.0,
          unit: 'kg',
          lastUpdated: DateTime.now(),
        ),
        Price(
          id: '3',
          wholesalerRef: FakeDocumentReference('wholesalers/w3'),
          productRef: FakeDocumentReference('products/p1'),
          price: 350.0,
          unit: 'kg',
          lastUpdated: DateTime.now(),
        ),
      ];

      // Sort low to high
      prices.sort((a, b) => a.price.compareTo(b.price));
      expect(prices[0].price, equals(150.0));
      expect(prices[1].price, equals(250.0));
      expect(prices[2].price, equals(350.0));

      // Sort high to low
      prices.sort((a, b) => b.price.compareTo(a.price));
      expect(prices[0].price, equals(350.0));
      expect(prices[1].price, equals(250.0));
      expect(prices[2].price, equals(150.0));
    });
  });
}
