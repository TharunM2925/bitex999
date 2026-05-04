import asyncio
import httpx
import uuid
import json
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
from sqlalchemy import text
from app.utils.jwt import create_access_token

DB_URL = "postgresql+asyncpg://postgres:1234567890@localhost:5432/bitex"
BASE_URL = "http://localhost:8000"

async def setup_test_data():
    engine = create_async_engine(DB_URL)
    async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    
    async with async_session() as db:
        # Create a customer
        cust_phone = "+919999990001"
        res = await db.execute(text("SELECT id FROM users WHERE phone = :phone"), {"phone": cust_phone})
        cust_id = res.scalar()
        if not cust_id:
            cust_id = uuid.uuid4()
            await db.execute(text("INSERT INTO users (id, phone, role, is_verified, name) VALUES (:id, :phone, 'CUSTOMER', true, 'Test Cust')"), {"id": cust_id, "phone": cust_phone})
            
        # Create a delivery partner
        partner_phone = "+919999990002"
        res = await db.execute(text("SELECT id FROM users WHERE phone = :phone"), {"phone": partner_phone})
        user_id = res.scalar()
        if not user_id:
            user_id = uuid.uuid4()
            await db.execute(text("INSERT INTO users (id, phone, role, partner_status, is_verified, name) VALUES (:id, :phone, 'DELIVERY_PARTNER', 'KYC_APPROVED', true, 'Test Partner')"), {"id": user_id, "phone": partner_phone})
            
        res = await db.execute(text("SELECT id FROM delivery_partners WHERE user_id = :uid"), {"uid": user_id})
        partner_id = res.scalar()
        if not partner_id:
            partner_id = uuid.uuid4()
            await db.execute(text("INSERT INTO delivery_partners (id, user_id, fe_id, city, vehicle_type) VALUES (:id, :uid, 'FE123', 'Bangalore', 'BIKE')"), {"id": partner_id, "uid": user_id})

        # Reset partner state just in case it was online from a previous run
        await db.execute(text("UPDATE delivery_partners SET is_online = FALSE WHERE user_id = :uid"), {"uid": user_id})
        await db.execute(text("UPDATE partner_shifts SET ended_at = now() WHERE partner_id = :pid AND ended_at IS NULL"), {"pid": partner_id})

        await db.execute(text("UPDATE restaurants SET latitude=19.0760, longitude=72.8777 WHERE slug='spice-garden'"))
        
        # Get spice-garden menu items
        res = await db.execute(text("SELECT id FROM restaurants WHERE slug='spice-garden'"))
        rest_id = res.scalar()
        
        res = await db.execute(text("SELECT id FROM menu_items WHERE restaurant_id = :rid LIMIT 1"), {"rid": rest_id})
        menu_item_id = res.scalar()
        
        # Ensure address exists for customer
        res = await db.execute(text("SELECT id FROM addresses WHERE user_id = :uid LIMIT 1"), {"uid": cust_id})
        address_id = res.scalar()
        if not address_id:
            address_id = uuid.uuid4()
            await db.execute(text("INSERT INTO addresses (id, user_id, label, full_address, latitude, longitude) VALUES (:id, :uid, 'HOME', '123 Customer St', 19.0820, 72.8850)"), {"id": address_id, "uid": cust_id})

        # Clear cart and add item
        await db.execute(text("DELETE FROM cart_items WHERE user_id = :uid"), {"uid": cust_id})
        await db.execute(text("INSERT INTO cart_items (id, user_id, restaurant_id, menu_item_id, quantity) VALUES (:id, :uid, :rid, :mid, 1)"), {"id": uuid.uuid4(), "uid": cust_id, "rid": rest_id, "mid": menu_item_id})

        await db.commit()
        
        cust_token = create_access_token(str(cust_id), phone=cust_phone, role="CUSTOMER")
        partner_token = create_access_token(str(user_id), phone=partner_phone, role="DELIVERY_PARTNER", partner_id=str(partner_id))
        
        return cust_token, partner_token, cust_id, partner_id, address_id

async def run_tests():
    cust_token, partner_token, cust_id, partner_id, address_id = await setup_test_data()
    
    partner_headers = {"Authorization": f"Bearer {partner_token}", "Content-Type": "application/json"}
    cust_headers = {"Authorization": f"Bearer {cust_token}", "Content-Type": "application/json"}
    
    async with httpx.AsyncClient(base_url=BASE_URL) as client:
        print("\n--- Test 1 — go online ---")
        r1 = await client.post("/api/v1/partner/duty/start", headers=partner_headers, json={"latitude": 19.0760, "longitude": 72.8777})
        print(r1.status_code, json.dumps(r1.json(), indent=2))
        
        print("\n--- Test 2 — go online again (duplicate) ---")
        r2 = await client.post("/api/v1/partner/duty/start", headers=partner_headers, json={"latitude": 19.0760, "longitude": 72.8777})
        print(r2.status_code, json.dumps(r2.json(), indent=2))

        print("\n--- Test 3 — place customer order (triggers auto-assign) ---")
        r3 = await client.post("/api/v1/orders", headers=cust_headers, json={"delivery_address_id": str(address_id), "payment_method": "COD"})
        print("Order placed:", r3.status_code)
        
        # Wait a bit for background assignment
        await asyncio.sleep(2)
        
        engine = create_async_engine(DB_URL)
        async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
        async with async_session() as db:
            res = await db.execute(text("SELECT id, status, partner_id FROM delivery_assignments ORDER BY assigned_at DESC LIMIT 1"))
            assignment = res.fetchone()
            print(f"DB Check: Assignment created = {bool(assignment)}")
            if assignment:
                print(f"Status: {assignment[1]}, Partner: {assignment[2]}")
                assignment_id = assignment[0]
            else:
                print("Failed to create assignment")
                return

        print("\n--- Test 4 — accept assignment ---")
        r4 = await client.post(f"/api/v1/partner/assignments/{assignment_id}/accept", headers=partner_headers)
        print(r4.status_code, json.dumps(r4.json(), indent=2))

        print("\n--- Test 5 — progress through lifecycle ---")
        r5a = await client.post(f"/api/v1/partner/assignments/{assignment_id}/reached-restaurant", headers=partner_headers)
        print("Reached Restaurant:", r5a.status_code)
        
        r5b = await client.post(f"/api/v1/partner/assignments/{assignment_id}/picked-up", headers=partner_headers)
        print("Picked Up:", r5b.status_code)
        
        r5c = await client.post(f"/api/v1/partner/assignments/{assignment_id}/reached-customer", headers=partner_headers)
        print("Reached Customer:", r5c.status_code)

        print("\n--- Test 6 — deliver with wrong OTP ---")
        r6 = await client.post(f"/api/v1/partner/assignments/{assignment_id}/deliver", headers=partner_headers, json={"otp": "0000"})
        print(r6.status_code, json.dumps(r6.json(), indent=2))

        print("\n--- Test 7 — deliver with correct OTP ---")
        async with async_session() as db:
            res = await db.execute(text("SELECT otp FROM delivery_otps WHERE assignment_id = :aid"), {"aid": assignment_id})
            otp = res.scalar()
            
        r7 = await client.post(f"/api/v1/partner/assignments/{assignment_id}/deliver", headers=partner_headers, json={"otp": otp})
        print(r7.status_code, json.dumps(r7.json(), indent=2))

        print("\n--- Test 8 — go offline after delivery ---")
        r8 = await client.post("/api/v1/partner/duty/stop", headers=partner_headers)
        print(r8.status_code, json.dumps(r8.json(), indent=2))

if __name__ == "__main__":
    asyncio.run(run_tests())
