#!/usr/bin/env python3
"""
Scrapes ALL products from a public Telegram channel using t.me/s/ pagination.
No API key or admin access required — works for any public channel.
"""

import requests
from bs4 import BeautifulSoup
import json
import re
import sys
import time

def scrape_channel(channel_name, max_pages=50):
    """Scrape all posts from a public Telegram channel via web preview pagination."""
    
    base_url = f"https://t.me/s/{channel_name}"
    all_products = []
    seen_names = set()
    page = 0
    before_id = None
    wholesaler_info = {
        'name': '',
        'phone': '',
        'address': '',
    }
    
    while page < max_pages:
        page += 1
        url = base_url if before_id is None else f"{base_url}?before={before_id}"
        print(f"  Fetching page {page}: {url}")
        
        try:
            resp = requests.get(url, timeout=10, headers={
                'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36'
            })
            if resp.status_code != 200:
                print(f"  HTTP {resp.status_code}, stopping.")
                break
        except Exception as e:
            print(f"  Error: {e}")
            break
        
        soup = BeautifulSoup(resp.text, 'html.parser')
        
        # Get channel title on first page
        if page == 1:
            title_el = soup.select_one('.tgme_channel_info_header_title')
            if title_el:
                wholesaler_info['name'] = title_el.get_text(strip=True)
        
        messages = soup.select('.tgme_widget_message')
        if not messages:
            print(f"  No messages found on page {page}, stopping.")
            break
        
        # Get the oldest message ID for pagination
        message_ids = []
        for msg in messages:
            data_post = msg.get('data-post', '')
            if '/' in data_post:
                try:
                    msg_id = int(data_post.split('/')[-1])
                    message_ids.append(msg_id)
                except ValueError:
                    pass
        
        if not message_ids:
            break
        
        oldest_id = min(message_ids)
        if before_id is not None and oldest_id >= before_id:
            print(f"  No older messages, stopping.")
            break
        before_id = oldest_id
        
        # Parse each message
        for msg in messages:
            text_el = msg.select_one('.tgme_widget_message_text')
            if not text_el:
                continue
            text = text_el.get_text('\n', strip=True)
            
            # Extract wholesaler info
            if not wholesaler_info['phone']:
                phone_match = re.search(r'(?:Mo|Call|WhatsApp|Phone)[.\s]*(?:No)?[.\s:]*(\d{10})', text, re.I)
                if phone_match:
                    wholesaler_info['phone'] = phone_match.group(1)
                else:
                    general_phone = re.search(r'\b(\d{10})\b', text)
                    if general_phone:
                        wholesaler_info['phone'] = general_phone.group(1)
            
            if not wholesaler_info['address']:
                addr_match = re.search(r'(?:ADD|ADDRESS|Location)\s*:\s*(.+?)(?:\n|$)', text, re.I)
                if addr_match:
                    wholesaler_info['address'] = addr_match.group(1).strip()
            
            # Check if this is a product post (has a price)
            price_match = re.search(r'(?:Price|PRICE)\s*(?::|-|–)?\s*₹?\s*(\d+)', text, re.I)
            if not price_match:
                # Also try Rs pattern
                price_match = re.search(r'(?:Rs\.?|₹)\s*(\d+)', text, re.I)
            if not price_match:
                continue
            
            price = float(price_match.group(1))
            if price <= 0:
                continue
            
            # Extract product name (first meaningful line)
            lines = [l.strip() for l in text.split('\n') if l.strip()]
            if not lines:
                continue
            
            product_name = lines[0]
            # Clean emoji and special chars
            product_name = re.sub(r'[^\w\s/\-()&,.]', '', product_name).strip()
            product_name = re.sub(r'^[-\s]+', '', product_name).strip()
            
            if not product_name or len(product_name) < 3:
                if len(lines) > 1:
                    product_name = re.sub(r'[^\w\s/\-()&,.]', '', lines[1]).strip()
                    product_name = re.sub(r'^[-\s]+', '', product_name).strip()
            
            if not product_name or len(product_name) < 3:
                continue
            
            # Skip non-product posts
            skip_words = ['join', 'inquiry', 'contact', 'subscribe', 'follow']
            if any(w in product_name.lower() for w in skip_words):
                continue
            
            # Deduplicate
            name_key = product_name.lower().strip()
            if name_key in seen_names:
                continue
            seen_names.add(name_key)
            
            # Extract image
            image_url = None
            photo_el = msg.select_one('.tgme_widget_message_photo_wrap')
            if photo_el:
                style = photo_el.get('style', '')
                img_match = re.search(r"background-image:url\('([^']+)'\)", style)
                if img_match:
                    image_url = img_match.group(1)
            
            # Extract MRP if available
            mrp = None
            mrp_match = re.search(r'(?:MRP|M\.R\.P)\s*(?::|-|–)?\s*₹?\s*(\d+)', text, re.I)
            if mrp_match:
                mrp = float(mrp_match.group(1))
            
            # Extract unit/packing
            unit = '1 piece'
            unit_match = re.search(r'(\d+)\s*/\s*(?:cartoon|carton|box|pack)', text, re.I)
            if unit_match:
                unit = f"{unit_match.group(0)}"
            else:
                unit_match2 = re.search(r'(\d+)\s*(?:pc|pcs|piece|pieces)\s*/\s*(?:cartoon|carton|box)', text, re.I)
                if unit_match2:
                    unit = unit_match2.group(0)

            # Auto-categorize
            category = 'GENERAL MERCHANDISE'
            name_upper = product_name.upper()
            if any(w in name_upper for w in ['BAG', 'BACKPACK', 'DUFFEL', 'SUITCASE', 'LUGGAGE']):
                category = 'BAGS & LUGGAGE'
            elif any(w in name_upper for w in ['CAR', 'KEY CHAIN', 'VEHICLE', 'MOBILE HOLDER']):
                category = 'CAR ACCESSORIES'
            elif any(w in name_upper for w in ['KITCHEN', 'CONTAINER', 'ICE', 'SAUCE', 'LUNCH', 'BOTTLE', 'CUTTER', 'SLICER', 'TRAY', 'LID', 'DISPENSER']):
                category = 'HOME & KITCHEN PRODUCTS'
            elif any(w in name_upper for w in ['CLEAN', 'CLOTH', 'MOP', 'LINT', 'MICROFIBER']):
                category = 'CLEANING TOOLS'
            elif any(w in name_upper for w in ['BELT', 'WATCH', 'FASHION']):
                category = 'APPAREL ACCESSORIES'
            elif any(w in name_upper for w in ['PET', 'COMB', 'GROOMING', 'CAT', 'DOG']):
                category = 'PET GROOMING'
            elif any(w in name_upper for w in ['LIGHT', 'LAMP', 'LED', 'SOLAR']):
                category = 'LIGHTING'
            elif any(w in name_upper for w in ['HOOK', 'RACK', 'ORGANIZER', 'SHELF']):
                category = 'HARDWARE PRODUCTS'
            
            all_products.append({
                'name': product_name,
                'price': price,
                'mrp': mrp,
                'unit': unit,
                'category': category,
                'imageUrl': image_url,
            })
        
        # Small delay to be polite
        time.sleep(0.3)
    
    return wholesaler_info, all_products


def main():
    channel = sys.argv[1] if len(sys.argv) > 1 else 'SAHAJANANDSALESSURAT'
    # Clean the channel name
    channel = channel.strip().rstrip('/')
    if '/' in channel:
        channel = channel.split('/')[-1]
    if channel.startswith('@'):
        channel = channel[1:]
    
    print(f"Scraping public Telegram channel: @{channel}")
    print("=" * 60)
    
    wholesaler_info, products = scrape_channel(channel)
    
    print(f"\n{'=' * 60}")
    print(f"Wholesaler: {wholesaler_info['name']}")
    print(f"Phone: {wholesaler_info['phone']}")
    print(f"Address: {wholesaler_info['address']}")
    print(f"Total unique products found: {len(products)}")
    print("=" * 60)
    
    # Save to JSON
    output = {
        'wholesaler': wholesaler_info,
        'products': products,
        'channel': channel,
        'total_products': len(products),
    }
    
    output_path = f"scraped_{channel}.json"
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(output, f, indent=2, ensure_ascii=False)
    
    print(f"\nSaved to: {output_path}")
    
    # Print first 5 products as preview
    for i, p in enumerate(products[:5]):
        print(f"\n  {i+1}. {p['name']}")
        print(f"     Price: ₹{p['price']} | MRP: {p.get('mrp', 'N/A')} | Category: {p['category']}")


if __name__ == '__main__':
    main()
