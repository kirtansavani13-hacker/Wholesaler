import os
import requests
from bs4 import BeautifulSoup
import re
import json
from datetime import datetime
from supabase import create_client, Client
from dotenv import load_dotenv

# Load .env from parent directory
load_dotenv(os.path.join(os.path.dirname(__file__), '..', '.env'))

SUPABASE_URL = os.environ.get("SUPABASE_URL")
SUPABASE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")

if not SUPABASE_URL or not SUPABASE_KEY:
    print("Warning: SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY not set. Exiting.")
    exit(1)

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

def clean_text(text):
    if not text: return ""
    text = re.sub(r'[\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF]', '', text).strip()
    text = re.sub(r'^[-\s•🟢🔴🔥⚡️✅✨🌟💥📞🛡️⭐📍]+', '', text).strip()
    return text

def scrape_channel(channel):
    channel_id = channel['id']
    handle = channel['telegram_handle']
    wholesaler_id = channel['wholesaler_id']
    
    url = f"https://t.me/s/{handle}"
    started_at = datetime.utcnow().isoformat()
    
    response = requests.get(url)
    if response.status_code != 200:
        log_scrape_run(channel_id, handle, started_at, "failed", 0, 0, 0, f"HTTP {response.status_code}")
        return

    soup = BeautifulSoup(response.text, 'html.parser')
    messages = soup.select('.tgme_widget_message')
    
    parsed_offerings = []

    for msg in messages:
        text_element = msg.select_one('.tgme_widget_message_text')
        if not text_element: continue
        
        text = text_element.get_text(separator='\n')
        
        price_match = re.search(r'(?:Price|PRICE)[\s:|-]*₹?\s*(\d+)', text, re.IGNORECASE)
        if not price_match: continue
        
        price = float(price_match.group(1))
        if price <= 0: continue

        lines = [line.strip() for line in text.split('\n') if line.strip()]
        if not lines: continue

        product_name = clean_text(lines[0])
        
        if not product_name or 'JOIN' in product_name.upper() or 'INQUIRY' in product_name.upper():
            if len(lines) > 1:
                product_name = clean_text(lines[1])
                
        if not product_name or len(product_name) < 3:
            if len(product_name) > 100:
                product_name = product_name.split('|')[0].strip()
            if len(product_name) < 3:
                continue

        image_url = None
        photo_element = msg.select_one('.tgme_widget_message_photo_wrap')
        if photo_element and photo_element.has_attr('style'):
            style = photo_element['style']
            img_match = re.search(r"background-image:url\('([^']+)'\)", style)
            if img_match:
                image_url = img_match.group(1)

        if any(o['productName'].lower() == product_name.lower() for o in parsed_offerings):
            continue

        parsed_offerings.append({
            'productName': product_name,
            'price': price,
            'unit': '1 piece',
            'imageUrl': image_url
        })

    print(f"[{handle}] Found {len(parsed_offerings)} offerings.")
    
    products_new = 0
    products_updated = 0
    
    for item in parsed_offerings:
        normalized_name = item['productName'].lower().strip()
        
        # Upsert Product by normalized_name
        product_res = supabase.table('products').select('*').eq('normalized_name', normalized_name).execute()
        product_id = None
        if len(product_res.data) > 0:
            product_id = product_res.data[0]['id']
            # update
            supabase.table('products').update({
                'name': item['productName'],
                'image_url': item['imageUrl']
            }).eq('id', product_id).execute()
        else:
            insert_res = supabase.table('products').insert({
                'name': item['productName'],
                'normalized_name': normalized_name,
                'image_url': item['imageUrl']
            }).execute()
            product_id = insert_res.data[0]['id']
            products_new += 1
            
        # Upsert Price
        if wholesaler_id:
            price_res = supabase.table('prices').select('*').eq('product_id', product_id).eq('wholesaler_id', wholesaler_id).execute()
            if len(price_res.data) > 0:
                price_id = price_res.data[0]['id']
                supabase.table('prices').update({
                    'price': item['price'],
                    'unit': item['unit']
                }).eq('id', price_id).execute()
                products_updated += 1
            else:
                supabase.table('prices').insert({
                    'product_id': product_id,
                    'wholesaler_id': wholesaler_id,
                    'price': item['price'],
                    'unit': item['unit']
                }).execute()
                products_new += 1 # consider it a new offering

    # Update channel last scraped
    supabase.table('channels').update({'last_scraped_at': datetime.utcnow().isoformat()}).eq('id', channel_id).execute()

    log_scrape_run(channel_id, handle, started_at, "success", len(parsed_offerings), products_new, products_updated, None)


def log_scrape_run(channel_id, handle, started_at, status, found, new, updated, error):
    finished_at = datetime.utcnow().isoformat()
    data = {
        'channel_id': channel_id,
        'channel_handle': handle,
        'started_at': started_at,
        'finished_at': finished_at,
        'status': status,
        'products_found': found,
        'products_new': new,
        'products_updated': updated,
        'error_message': error
    }
    supabase.table('scrape_runs').insert(data).execute()

def main():
    print("Starting Scraper Job...")
    channels_res = supabase.table('channels').select('*').eq('is_active', True).execute()
    channels = channels_res.data
    print(f"Found {len(channels)} active channels to scrape.")
    
    for channel in channels:
        try:
            scrape_channel(channel)
        except Exception as e:
            print(f"Error scraping {channel['telegram_handle']}: {e}")
            log_scrape_run(channel['id'], channel['telegram_handle'], datetime.utcnow().isoformat(), "failed", 0, 0, 0, str(e))
            
    print("Scraper Job Finished.")

if __name__ == "__main__":
    main()
