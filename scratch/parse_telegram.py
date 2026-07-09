import re
import html
import random

def parse_html_to_dart():
    html_path = 'scratch/telegram_raw.html'
    try:
        with open(html_path, 'r', encoding='utf-8') as f:
            content = f.read()
    except Exception as e:
        print(f"Error reading file: {e}")
        return

    # Find message blocks (containing media and text)
    # Each message is wrapped in a class tgme_widget_message
    message_blocks = re.findall(r'<div class="tgme_widget_message\s[^>]*>(.*?)<div class="tgme_widget_message_footer', content, re.DOTALL)

    products = []
    seen_titles = set()

    # Pre-defined category mapper based on product names
    category_map = {
        'BAG': 'BAGS & LUGGAGE',
        'BACKPACK': 'BAGS & LUGGAGE',
        'KEY': 'CAR ACCESSORIES',
        'SAUCE': 'HOME & KITCHEN PRODUCTS',
        'CONTAINER': 'HOME & KITCHEN PRODUCTS',
        'ICE': 'HOME & KITCHEN PRODUCTS',
        'CLOTH': 'CLEANING TOOLS',
        'BELT': 'APPAREL ACCESSORIES',
        'URINE': 'MEDICAL & ELDERLY CARE',
        'COMB': 'PET GROOMING',
        'BRUSH': 'PET GROOMING',
    }

    for idx, block in enumerate(message_blocks):
        # Extract Image URL
        image_url = None
        img_match = re.search(r"background-image:url\('([^']+)'\)", block)
        if img_match:
            image_url = img_match.group(1)

        # Extract Text block
        text_match = re.search(r'<div class="tgme_widget_message_text js-message_text"[^>]*>(.*?)</div>', block, re.DOTALL)
        if not text_match:
            continue
            
        div = text_match.group(1)
        text_clean = div.replace('<br/>', '\n').replace('<br>', '\n')
        text_clean = re.sub(r'<[^>]+>', '', text_clean)  # Strip tags
        
        lines = [html.unescape(line.strip()) for line in text_clean.split('\n') if line.strip()]
        if not lines:
            continue
            
        title = lines[0]
        # Clean emojis
        title = re.sub(r'[🟢🔴🔥⚡️✅✨🌟💥📞🛡️⭐📍]', '', title).strip()
        title = re.sub(r'^[-\s•]+', '', title).strip()
        
        if not title or any(k in title.upper() for k in ['JOIN', 'INQUIRY', 'LOCATION', 'CALL / WHATSAPP', 'ADD :']):
            continue

        if any(k in title.upper() for k in ['NEW ARRIVAL', 'STOCK IN', 'NEW ARRIVALS']):
            if len(lines) > 1:
                title = lines[1]
                title = re.sub(r'[🟢🔴🔥⚡️✅✨🌟💥📞🛡️⭐📍]', '', title).strip()
                title = re.sub(r'^[-\s•]+', '', title).strip()
                if any(k in title.upper() for k in ['JOIN', 'INQUIRY', 'LOCATION', 'CALL / WHATSAPP', 'ADD :']):
                    continue

        # Extract Price
        price = None
        price_match = re.search(r'(?:Price|PRICE)\s*(?::|-)?\s*₹?\s*(\d+(?:,\d+)?(?:\.\d+)?)', text_clean)
        if price_match:
            price_str = price_match.group(1).replace(',', '')
            try:
                price = float(price_str)
            except ValueError:
                pass
        
        if not price:
            price_match = re.search(r'₹\s*(\d+)', text_clean)
            if price_match:
                price = float(price_match.group(1))

        if not price:
            continue

        # Clean title & escape single quotes
        title_escaped = title.replace("'", "\\'").replace('"', '\\"')

        if title.lower() in seen_titles:
            continue
        seen_titles.add(title.lower())

        # Determine Category
        category = 'GENERAL MERCHANDISE'
        for key, cat in category_map.items():
            if key in title.upper():
                category = cat
                break

        # Calculate Simulated MRP & Discount
        # Let's say discount is between 30% and 70%
        discount = random.choice([35, 40, 50, 60, 69])
        mrp = round((price / (1 - discount / 100.0)), -1) # Round to nearest 10
        if mrp <= price:
            mrp = price + 50
        
        # Generate HSN code
        hsn_code = f"HSN: {random.randint(3000, 9999)} - 18%"
        
        # Generate Stock
        stock_qty = random.randint(10, 99)

        products.append({
            'name': title_escaped,
            'price': price,
            'imageUrl': image_url,
            'category': category,
            'mrp': mrp,
            'discount': discount,
            'stock': stock_qty,
            'hsn': hsn_code
        })

    print(f"Successfully cleaned and parsed {len(products)} products with images.")

    # Write Dart code
    dart_code = """import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/wholesaler.dart';
import '../models/price.dart';

class MockFakeDocRef implements DocumentReference<Map<String, dynamic>> {
  @override
  final String path;
  MockFakeDocRef(this.path);

  @override
  String get id => path.split('/').last;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final List<Wholesaler> initialMockWholesalers = [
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

final List<Product> initialMockProducts = [
"""

    for i, p in enumerate(products):
        img_str = f"'{p['imageUrl']}'" if p['imageUrl'] else "null"
        dart_code += f"  Product(id: 'p{i+1}', name: '{p['name']}', category: '{p['category']}', imageUrl: {img_str}, mrp: {p['mrp']}, stock: {p['stock']}, hsn: '{p['hsn']}'),\n"

    dart_code += "];\n\nfinal List<Price> initialMockPrices = [\n"

    for i, p in enumerate(products):
        dart_code += f"""  Price(
    id: 'pr{i+1}',
    wholesalerRef: MockFakeDocRef('wholesalers/w1'),
    productRef: MockFakeDocRef('products/p{i+1}'),
    price: {p['price']},
    unit: '1 piece',
    lastUpdated: DateTime.now(),
    wholesaler: initialMockWholesalers[0],
  ),
"""

    dart_code += "];\n"

    # Write file
    with open('lib/services/mock_data.dart', 'w', encoding='utf-8') as f:
        f.write(dart_code)
    print("Generated lib/services/mock_data.dart")

if __name__ == '__main__':
    parse_html_to_dart()
