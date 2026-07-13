import os
from supabase import create_client, Client
from dotenv import load_dotenv

# Load .env from parent directory
load_dotenv(os.path.join(os.path.dirname(__file__), '..', '.env'))

SUPABASE_URL = os.environ.get("SUPABASE_URL")
SUPABASE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

def seed_database():
    print("Seeding database...")

    # 1. Create Super Admin Auth User
    print("Creating admin user (admin@admin.com)...")
    try:
        user = supabase.auth.admin.create_user({
            "email": "admin@admin.com",
            "password": "adminpassword123",
            "email_confirm": True
        })
        user_id = user.user.id
        print(f"User created with ID: {user_id}")
    except Exception as e:
        print(f"Error creating user (maybe already exists?): {e}")
        # If user exists, we need to fetch their ID. But for simplicity, we assume this is fresh.
        return

    # 2. Insert into Profiles table
    print("Assigning super_admin role...")
    supabase.table('profiles').insert({
        "id": user_id,
        "display_name": "Super Admin",
        "role": "super_admin",
        "is_active": True
    }).execute()

    # 3. Create a Wholesaler
    print("Creating a Wholesaler...")
    wholesaler_res = supabase.table('wholesalers').insert({
        "name": "Sahajanand Sales",
        "phone": "+91 00000 00000",
        "email": "contact@sahajanand.com",
        "address": "Surat, Gujarat",
        "latitude": 21.2158,
        "longitude": 72.8251
    }).execute()
    wholesaler_id = wholesaler_res.data[0]['id']

    # 4. Create the Telegram Channel link
    print("Adding Telegram channel to scrape...")
    supabase.table('channels').insert({
        "telegram_handle": "SAHAJANANDSALESSURAT",
        "wholesaler_id": wholesaler_id,
        "is_active": True,
        "created_by": user_id
    }).execute()

    print("\n✅ Seed complete!")
    print("You can now run: python scraper.py")
    print("And log into the Flutter app with admin@admin.com / adminpassword123")

if __name__ == "__main__":
    seed_database()
