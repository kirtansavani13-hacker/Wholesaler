import json
import os

def generate():
    json_path = 'scraped_SAHAJANANDSALESSURAT.json'
    with open(json_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    products = data['products']
    
    out = []
    out.append("// Generated initial mock data from scraped Telegram channel SAHAJANANDSALESSURAT")
    out.append("import 'package:cloud_firestore/cloud_firestore.dart';")
    out.append("import '../models/product.dart';")
    out.append("import '../models/wholesaler.dart';")
    out.append("import '../models/price.dart';\n")
    
    out.append("""class MockFakeDocRef implements DocumentReference<Map<String, dynamic>> {
  @override
  final String path;
  MockFakeDocRef(this.path);

  @override
  String get id => path.split('/').last;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
""")

    out.append("""final List<Wholesaler> initialMockWholesalers = [
  Wholesaler(
    id: 'w1',
    name: 'SAHAJANAND MARKETING',
    phone: '9723841373',
    email: 'sahajanand@marketing.com',
    address: 'DOME NO. 05 KEVADIYA FARM NEAR SAHAJ IMPERIA, HARIDARSHAN NO KHADO, VEDROAD, SURAT - 395004',
    location: const GeoPoint(21.2266, 72.8252),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  )
];
""")

    out.append("final List<Product> initialMockProducts = [")
    for i, p in enumerate(products):
        id_str = f"p_ss_{i+1}"
        name = p['name'].replace("'", "\\'")
        category = p['category']
        img = p['imageUrl']
        mrp = p.get('mrp') or (p['price'] * 1.5)
        
        # Determine HSN based on category
        hsn = 'HSN: 3924 - 18%'
        if 'BAG' in category:
            hsn = 'HSN: 4202 - 18%'
        elif 'CAR' in category:
            hsn = 'HSN: 8708 - 18%'
        elif 'LIGHT' in category or 'LAMP' in category:
            hsn = 'HSN: 9405 - 18%'
        
        img_line = f"    imageUrl: '{img}'," if img else "    imageUrl: null,"
        out.append(f"""  Product(
    id: '{id_str}',
    name: '{name}',
    category: '{category}',
{img_line}
    mrp: {mrp},
    stock: 50,
    hsn: '{hsn}',
  ),""")
    out.append("];\n")

    out.append("final List<Price> initialMockPrices = [")
    for i, p in enumerate(products):
        id_str = f"p_ss_{i+1}"
        pr_id = f"pr_ss_{i+1}"
        price = p['price']
        unit = p['unit'].replace("'", "\\'")
        out.append(f"""  Price(
    id: '{pr_id}',
    wholesalerRef: MockFakeDocRef('wholesalers/w1'),
    productRef: MockFakeDocRef('products/{id_str}'),
    price: {price},
    unit: '{unit}',
    lastUpdated: DateTime.now(),
    wholesaler: initialMockWholesalers[0],
  ),""")
    out.append("];")

    target_path = 'lib/services/mock_data.dart'
    with open(target_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(out))
    print(f"Successfully generated {len(products)} products in mock_data.dart!")

if __name__ == '__main__':
    generate()
