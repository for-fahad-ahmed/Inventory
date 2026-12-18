-- =====================================================================
-- seed.sql  -  populates the whole inventory/sales database (PostgreSQL)
-- Result: 8 users, 12 categories, 15 suppliers, 120 products,
--         100 customers, 150 purchases (~600 lines), 600 sales (~1500 lines),
--         payments, stock_movements and a matching inventory table.
--
-- Enum labels (from enums.py; SQLAlchemy SAEnum stores the member NAMES):
--   role              : OWNER, USER
--   paymentstatus     : UNPAID, PARTIAL, PAID
--   purchasestatus    : DRAFT, PENDING, COMPLETED, CANCELLED
--   paymentmethod     : CASH, CARD
--   stockmovementtype : PURCHASE, SALE, PURCHASE_CANCELLATION
-- Type names assumed to be the lowercased class names. To double-check:
--   SELECT t.typname, string_agg(e.enumlabel, ', ' ORDER BY e.enumsortorder)
--   FROM pg_type t JOIN pg_enum e ON e.enumtypid = t.oid GROUP BY t.typname;
--
-- WARNING: the TRUNCATE below wipes all existing rows. Delete it if you
-- want to keep current data (ids are assumed to start at 1).
-- =====================================================================

BEGIN;

SELECT setseed(0.42);   -- reproducible "random" data

TRUNCATE stock_movements, payments, sale_details, sales,
         purchase_details, purchases, inventory, products,
         customers, suppliers, categories, users
RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------------
-- USERS  (default demo password for all seed users: Password123!)
-- ---------------------------------------------------------------------
INSERT INTO users (name, username, email, phone, password_hash, role, status, last_login_at, created_at)
SELECT v.name,
       v.username,
       v.username || '@shop.pk',
       '92300' || lpad(v.i::text, 7, '0'),
       '$argon2id$v=19$m=65536,t=3,p=4$ZAO5CBO5i15K9gcYATHvVA$/tO8GG79AsXxcfJcC05s5WlUPAQPqsnyRzcP1zJ0Qmw',
       v.role::role,
       TRUE,
       now() - random() * 10 * INTERVAL '1 day',
       now() - INTERVAL '400 days'
FROM (VALUES
    (1, 'Shop Owner',    'owner',         'OWNER'),
    (2, 'Hassan Raza',   'hassan.raza',   'OWNER'),
    (3, 'Ayesha Khan',   'ayesha.khan',   'USER'),
    (4, 'Bilal Ahmed',   'bilal.ahmed',   'USER'),
    (5, 'Fatima Malik',  'fatima.malik',  'USER'),
    (6, 'Usman Sheikh',  'usman.sheikh',  'USER'),
    (7, 'Zara Siddiqui', 'zara.siddiqui', 'USER'),
    (8, 'Omar Baig',     'omar.baig',     'USER')
) AS v(i, name, username, role);

-- ---------------------------------------------------------------------
-- CATEGORIES
-- ---------------------------------------------------------------------
INSERT INTO categories (name, description) VALUES
 ('Beverages',     'Soft drinks, juices, tea, coffee and water'),
 ('Dairy',         'Milk, yogurt, butter, cheese and eggs'),
 ('Bakery',        'Fresh and packaged bread, buns and baked goods'),
 ('Snacks',        'Chips, nuts, chocolates and light bites'),
 ('Grocery',       'Staples: rice, flour, sugar, oil, lentils and spices'),
 ('Frozen Foods',  'Frozen meat, vegetables, snacks and ice cream'),
 ('Personal Care', 'Hair, skin, oral and body care products'),
 ('Household',     'Cleaning supplies and everyday home essentials'),
 ('Stationery',    'Pens, paper, notebooks and office supplies'),
 ('Electronics',   'Cables, chargers, batteries and small gadgets'),
 ('Cosmetics',     'Makeup and beauty products'),
 ('Pharmacy',      'Over-the-counter medicines and health supplies');

-- ---------------------------------------------------------------------
-- SUPPLIERS
-- ---------------------------------------------------------------------
INSERT INTO suppliers (name, contact_person, email, phone, address, status, created_at)
SELECT s.name,
       (ARRAY['Ahmed','Ali','Hassan','Usman','Bilal','Hamza','Fahad','Zain','Omar','Saad'])[1 + i % 10]
         || ' ' ||
       (ARRAY['Khan','Malik','Sheikh','Qureshi','Siddiqui','Ansari','Baig','Memon','Jamil','Raza'])[1 + (i * 3) % 10],
       'sales' || i || '@supplier.pk',
       '92213' || lpad(i::text, 7, '0'),
       'Plot ' || (10 + i * 13) || ', ' ||
       (ARRAY['SITE Area','Korangi Industrial Area','Port Qasim','Federal B Area','Shershah'])[1 + i % 5] ||
       ', Karachi',
       i <> 15,                                   -- one inactive supplier
       now() - INTERVAL '420 days'
FROM unnest(ARRAY[
    'Al-Noor Traders','Karachi Wholesale','Metro Distributors','Sunrise Supplies',
    'Pak Gulf Imports','Indus Trading Co','Bismillah Traders','Crescent Foods',
    'Habib Brothers','Star Mart Supply','Orient Agencies','Delta Distributors',
    'Sky Line Traders','Mehran Wholesale','Falcon Supplies'
]) WITH ORDINALITY AS s(name, i);

-- ---------------------------------------------------------------------
-- PRODUCTS  (12 categories x 10 items = 120)
-- ---------------------------------------------------------------------
WITH catalog(cat, items) AS (VALUES
 ('Beverages',     ARRAY['Mineral Water 1.5L','Cola 1.5L','Orange Juice 1L','Green Tea 100 Bags','Black Tea 430g','Instant Coffee 100g','Energy Drink 250ml','Lemon Soda 500ml','Mango Nectar 1L','Sports Drink 500ml']),
 ('Dairy',         ARRAY['Full Cream Milk 1L','Yogurt 400g','Butter 200g','Cheddar Cheese 200g','Cream 200ml','Eggs Dozen','Milk Powder 900g','Flavored Milk 250ml','Paneer 250g','Ghee 1kg']),
 ('Bakery',        ARRAY['White Bread Large','Brown Bread','Burger Buns 6pk','Croissant 4pk','Rusk 350g','Plain Cake 300g','Biscuits Family Pack','Cream Roll 6pk','Naan 4pk','Pizza Base 2pk']),
 ('Snacks',        ARRAY['Potato Chips 100g','Salted Peanuts 200g','Chocolate Bar 50g','Popcorn 90g','Cheese Puffs 80g','Chewing Gum 12pk','Cashew Nuts 150g','Wafers 8pk','Trail Mix 250g','Chocolate Cookies 150g']),
 ('Grocery',       ARRAY['Basmati Rice 5kg','Wheat Flour 10kg','Sugar 1kg','Cooking Oil 3L','Red Lentils 1kg','Chickpeas 1kg','Iodized Salt 800g','Red Chili Powder 200g','Tomato Ketchup 500g','Pasta 500g']),
 ('Frozen Foods',  ARRAY['Chicken Nuggets 1kg','French Fries 1kg','Beef Seekh Kebab 500g','Frozen Peas 500g','Frozen Paratha 5pk','Samosa 24pk','Fish Fillet 500g','Ice Cream 1L','Frozen Corn 400g','Chicken Patties 12pk']),
 ('Personal Care', ARRAY['Shampoo 400ml','Bath Soap 3pk','Toothpaste 150g','Toothbrush Medium','Hand Wash 250ml','Body Lotion 400ml','Deodorant Spray 150ml','Face Wash 100ml','Shaving Foam 200ml','Hair Oil 200ml']),
 ('Household',     ARRAY['Dish Soap 750ml','Laundry Detergent 2kg','Floor Cleaner 1L','Tissue Box 150pk','Garbage Bags 30pk','Air Freshener 300ml','Kitchen Towel 2pk','Bleach 1L','Glass Cleaner 500ml','Sponge Scrub 3pk']),
 ('Stationery',    ARRAY['Ballpoint Pens 10pk','A4 Paper Ream','Spiral Notebook','Permanent Marker','Highlighter 4pk','Stapler Medium','Glue Stick 3pk','Sticky Notes 5pk','Geometry Box','Scotch Tape 3pk']),
 ('Electronics',   ARRAY['USB Cable Type-C','Phone Charger 20W','Earbuds Wired','Power Bank 10000mAh','AA Batteries 4pk','LED Bulb 12W','Extension Cord 4-Way','USB Flash Drive 64GB','Bluetooth Speaker','Desk Lamp LED']),
 ('Cosmetics',     ARRAY['Lipstick Matte','Compact Powder','Kajal Pencil','Nail Polish','Face Cream 50g','Perfume 100ml','Mascara','Foundation 30ml','Eyeliner','Makeup Remover 150ml']),
 ('Pharmacy',      ARRAY['Paracetamol 500mg 20s','Antiseptic Liquid 250ml','Bandage Roll','ORS Sachets 10pk','Cough Syrup 120ml','Vitamin C 1000mg','Hand Sanitizer 250ml','Face Masks 50pk','Digital Thermometer','Antacid Tablets 20s'])
),
flat AS (
    SELECT c.id AS category_id, i.name,
           row_number() OVER (ORDER BY c.id, i.ord) AS rn
    FROM catalog k
    JOIN categories c ON c.name = k.cat
    CROSS JOIN LATERAL unnest(k.items) WITH ORDINALITY AS i(name, ord)
),
priced AS MATERIALIZED (
    SELECT rn, category_id, name,
           round((50 + random() * 1950)::numeric, 2) AS cost
    FROM flat
)
INSERT INTO products (product_code, name, description, category_id, supplier_id,
                      cost_price, selling_price, minimum_stock_lvl, status, created_at)
SELECT 'PRD-' || lpad(rn::text, 5, '0'),
       name,
       name || ' - sourced from supplier #' || (((rn - 1) % 15) + 1),
       category_id,
       ((rn - 1) % 15) + 1,
       cost,
       round((cost * (1.10 + random() * 0.40))::numeric, 2),   -- 10-50% margin
       10 + floor(random() * 41)::int,              -- min stock 10..50
       rn % 40 <> 0,                                -- a few inactive products
       now() - INTERVAL '400 days'
FROM priced;

-- ---------------------------------------------------------------------
-- CUSTOMERS  (some with NULL email / phone / address - all nullable)
-- ---------------------------------------------------------------------
INSERT INTO customers (name, email, phone, address, status, created_at)
SELECT x.fn || ' ' || x.ln,
       CASE WHEN i % 10 = 0 THEN NULL
            ELSE lower(x.fn) || '.' || lower(x.ln) || i || '@example.com' END,
       CASE WHEN i % 15 = 0 THEN NULL
            ELSE '92321' || lpad(i::text, 7, '0') END,
       CASE WHEN i % 8 = 0 THEN NULL
            ELSE 'House ' || (1 + (i * 7) % 300) || ', Block ' || chr(65 + i % 9) || ', ' ||
                 (ARRAY['Gulshan-e-Iqbal','DHA Phase 5','Clifton','North Nazimabad','Gulistan-e-Johar',
                        'PECHS','Malir','Saddar','Korangi','Bahadurabad','Nazimabad','FB Area'])[1 + i % 12] ||
                 ', Karachi' END,
       i % 12 <> 0,
       now() - (random() * 380) * INTERVAL '1 day'
FROM generate_series(1, 100) AS i
CROSS JOIN LATERAL (
    SELECT (ARRAY['Ahmed','Ali','Hassan','Usman','Bilal','Hamza','Fahad','Zain','Omar','Saad',
                  'Ayesha','Fatima','Sana','Hina','Maria','Zara','Noor','Iqra','Mehwish','Rabia'])[1 + i % 20] AS fn,
           (ARRAY['Khan','Malik','Sheikh','Qureshi','Siddiqui','Ansari','Baig','Memon','Jamil','Raza'])[1 + (i / 20 + i) % 10] AS ln
) AS x;

-- ---------------------------------------------------------------------
-- PURCHASES: build lines first, then headers, then details
-- ---------------------------------------------------------------------
CREATE TEMP TABLE tmp_pd ON COMMIT DROP AS
SELECT x.purchase_id, x.product_id, x.qty, x.unit_price,
       (x.qty * x.unit_price)::numeric(12,2) AS line_total
FROM (
    SELECT p AS purchase_id,
           pr.id AS product_id,
           (CASE
               WHEN pr.id = 58  THEN 26
               WHEN pr.id = 76  THEN 30
               WHEN pr.id = 115 THEN CASE WHEN p = 87 THEN 20 ELSE 21 END
               WHEN pr.id = 43  THEN CASE WHEN p = 96 THEN 20 ELSE 21 END
               WHEN pr.id = 61  THEN CASE WHEN p = 90 THEN 22 ELSE 23 END
               WHEN pr.id = 10  THEN CASE WHEN p = 72 THEN 22 ELSE 23 END
               WHEN pr.id = 88  THEN CASE WHEN p = 36 THEN 27 ELSE 28 END
               ELSE (50 + floor(random() * 101))::int
            END) AS qty,
           round((pr.cost_price * (0.95 + random() * 0.10))::numeric, 2) AS unit_price
    FROM generate_series(1, 150) AS p
    CROSS JOIN generate_series(1, 5) AS l
    JOIN products pr ON pr.id = (((p * 7) % 15) + 1) + 15 * ((p + l - 1) % 8)
    WHERE l <= 3 + p % 3                                            -- 3..5 lines per purchase
) x;

WITH agg AS MATERIALIZED (
    SELECT purchase_id AS id, sum(line_total) AS subtotal
    FROM tmp_pd GROUP BY purchase_id
),
d AS MATERIALIZED (
    SELECT id, subtotal,
           CASE WHEN id % 3 = 0 THEN round((subtotal * 0.05 * random())::numeric, 2) ELSE 0.00 END AS discount
    FROM agg
),
t AS MATERIALIZED (
    SELECT id, subtotal, discount, subtotal - discount AS total,
           CASE WHEN id % 20 IN (0, 1, 2) THEN 'UNPAID'   -- cancelled / draft / pending
                WHEN id % 10 IN (3, 4) THEN 'PARTIAL'
                ELSE 'PAID' END AS pstatus
    FROM d
)
INSERT INTO purchases (id, reference_number, purchase_date, supplier_id, user_id,
                       subtotal, discount, total, amount_paid,
                       payment_status, purchase_status, notes, created_at)
SELECT id,
       'PO-' || lpad(id::text, 5, '0'),
       CURRENT_DATE - (360 - id * 2),
       ((id * 7) % 15) + 1,
       2 + id % 2,                                  -- managers (users 2,3)
       subtotal, discount, total,
       CASE pstatus WHEN 'UNPAID'  THEN 0.00
                    WHEN 'PARTIAL' THEN round((total * (0.30 + 0.50 * random()))::numeric, 2)
                    ELSE total END,
       pstatus::paymentstatus,
       (CASE WHEN id % 20 = 0 THEN 'CANCELLED'
             WHEN id % 20 = 1 THEN 'DRAFT'
             WHEN id % 20 = 2 THEN 'PENDING'
             ELSE 'COMPLETED' END)::purchasestatus,
       CASE WHEN id % 5 = 0 THEN 'Bulk order - negotiated rate' END,
       (CURRENT_DATE - (360 - id * 2) + TIME '09:30')::timestamptz
FROM t;

INSERT INTO purchase_details (purchase_id, product_id, quantity, unit_price, line_total)
SELECT purchase_id, product_id, qty, unit_price, line_total
FROM tmp_pd
ORDER BY purchase_id, product_id;

-- ---------------------------------------------------------------------
-- SALES: build lines first, then headers, then details
-- ---------------------------------------------------------------------
CREATE TEMP TABLE tmp_sd ON COMMIT DROP AS
SELECT x.sale_id, x.product_id, x.qty, x.selling_price, x.cost_price,
       (x.qty * x.selling_price)::numeric(12,2) AS line_total
FROM (
    SELECT s AS sale_id,
           pr.id AS product_id,
           (1 + floor(random() * 5))::int AS qty,                   -- 1..5 units
           pr.selling_price,
           pr.cost_price
    FROM generate_series(1, 600) AS s
    CROSS JOIN generate_series(1, 4) AS l
    JOIN products pr ON pr.id = ((s * 17 + l * 29) % (SELECT count(*) FROM products)) + 1
    WHERE l <= 1 + s % 4                                            -- 1..4 lines per sale
) x;

WITH agg AS MATERIALIZED (
    SELECT sale_id AS id, sum(line_total) AS subtotal
    FROM tmp_sd GROUP BY sale_id
),
d AS MATERIALIZED (
    SELECT id, subtotal,
           CASE WHEN id % 5 = 0 THEN round((subtotal * 0.10 * random())::numeric, 2) ELSE 0.00 END AS discount
    FROM agg
),
t AS MATERIALIZED (
    SELECT id, subtotal, discount, subtotal - discount AS total,
           CASE WHEN id % 10 = 0 THEN 'UNPAID'
                WHEN id % 10 IN (1, 2) THEN 'PARTIAL'
                ELSE 'PAID' END AS pstatus
    FROM d
)
INSERT INTO sales (id, invoice_number, sale_date, customer_id, user_id,
                   subtotal, discount, total, amount_paid, payment_status)
SELECT id,
       'INV-' || lpad(id::text, 6, '0'),
       CURRENT_DATE - ((600 - id) / 10),            -- spread over the last 60 days
       ((id * 13) % 100) + 1,
       4 + id % 5,                                  -- cashiers (users 4..8)
       subtotal, discount, total,
       CASE pstatus WHEN 'UNPAID'  THEN 0.00
                    WHEN 'PARTIAL' THEN round((total * (0.30 + 0.50 * random()))::numeric, 2)
                    ELSE total END,
       pstatus::paymentstatus
FROM t;

INSERT INTO sale_details (sale_id, product_id, quantity, selling_price, cost_price, line_total)
SELECT sale_id, product_id, qty, selling_price, cost_price, line_total
FROM tmp_sd
ORDER BY sale_id, product_id;

-- ---------------------------------------------------------------------
-- PAYMENTS (one per sale/purchase that has amount_paid > 0)
-- ---------------------------------------------------------------------
INSERT INTO payments (sale_id, purchase_id, amount, method, paid_at, user_id, note)
SELECT s.id, NULL::int, s.amount_paid,
       (CASE s.id % 2 WHEN 0 THEN 'CASH' ELSE 'CARD' END)::paymentmethod,
       (s.sale_date + TIME '11:00' + (s.id % 360) * INTERVAL '1 minute')::timestamptz,
       s.user_id,
       CASE WHEN s.payment_status = 'PARTIAL' THEN 'Partial payment received' END
FROM sales s
WHERE s.amount_paid > 0
UNION ALL
SELECT NULL::int, p.id, p.amount_paid,
       (CASE p.id % 3 WHEN 0 THEN 'CARD' ELSE 'CASH' END)::paymentmethod,
       (p.purchase_date + TIME '15:00' + (p.id % 240) * INTERVAL '1 minute')::timestamptz,
       p.user_id,
       CASE WHEN p.payment_status = 'PARTIAL' THEN 'Advance paid to supplier' END
FROM purchases p
WHERE p.amount_paid > 0;

-- ---------------------------------------------------------------------
-- STOCK MOVEMENTS
--   COMPLETED purchases  -> PURCHASE (stock in)
--   CANCELLED purchases  -> PURCHASE (stock in) + PURCHASE_CANCELLATION (reversal)
--   DRAFT / PENDING      -> no movement (goods not received yet)
--   every sale line      -> SALE (stock out)
-- ---------------------------------------------------------------------
INSERT INTO stock_movements (product_id, movement_type, quantity_change,
                             sale_id, purchase_id, reason, user_id, created_at)
SELECT d.product_id, 'PURCHASE'::stockmovementtype, d.quantity,
       NULL::int, p.id, 'Stock received on ' || p.reference_number,
       p.user_id, p.created_at
FROM purchase_details d
JOIN purchases p ON p.id = d.purchase_id
WHERE p.purchase_status IN ('COMPLETED', 'CANCELLED')
UNION ALL
SELECT d.product_id, 'PURCHASE_CANCELLATION'::stockmovementtype, d.quantity,
       NULL::int, p.id, 'Purchase cancelled: ' || p.reference_number,
       p.user_id, p.created_at + INTERVAL '2 days'
FROM purchase_details d
JOIN purchases p ON p.id = d.purchase_id
WHERE p.purchase_status = 'CANCELLED'
UNION ALL
SELECT d.product_id, 'SALE'::stockmovementtype, d.quantity,
       s.id, NULL::int, 'Sold on ' || s.invoice_number,
       s.user_id, (s.sale_date + TIME '12:00')::timestamptz
FROM sale_details d
JOIN sales s ON s.id = d.sale_id;

-- ---------------------------------------------------------------------
-- INVENTORY = purchases in - cancellations - sales   (never negative)
-- ---------------------------------------------------------------------
INSERT INTO inventory (product_id, quantity_on_hand, updated_at)
SELECT pr.id,
       COALESCE(SUM(CASE WHEN m.movement_type = 'PURCHASE'
                         THEN m.quantity_change ELSE -m.quantity_change END), 0),
       now()
FROM products pr
LEFT JOIN stock_movements m ON m.product_id = pr.id
GROUP BY pr.id;

-- ---------------------------------------------------------------------
-- Fix sequences (purchases/sales were inserted with explicit ids)
-- ---------------------------------------------------------------------
SELECT setval(pg_get_serial_sequence('purchases', 'id'), (SELECT max(id) FROM purchases));
SELECT setval(pg_get_serial_sequence('sales',     'id'), (SELECT max(id) FROM sales));

COMMIT;

-- =====================================================================
-- All seed users default to password: Password123! (e.g. username: owner)
-- To change the password for all seed users, generate a new hash with:
--   uv run python -c "from argon2 import PasswordHasher; print(PasswordHasher().hash('NewPassword!'))"
-- then run:
--   UPDATE users SET password_hash = '<paste hash here>';
-- =====================================================================

-- ---------------------------------------------------------------------
-- Sanity checks (all "bad" counts should be 0)
-- ---------------------------------------------------------------------
-- SELECT 'users' t, count(*) FROM users UNION ALL SELECT 'categories', count(*) FROM categories
-- UNION ALL SELECT 'suppliers', count(*) FROM suppliers UNION ALL SELECT 'products', count(*) FROM products
-- UNION ALL SELECT 'customers', count(*) FROM customers UNION ALL SELECT 'purchases', count(*) FROM purchases
-- UNION ALL SELECT 'purchase_details', count(*) FROM purchase_details UNION ALL SELECT 'sales', count(*) FROM sales
-- UNION ALL SELECT 'sale_details', count(*) FROM sale_details UNION ALL SELECT 'payments', count(*) FROM payments
-- UNION ALL SELECT 'stock_movements', count(*) FROM stock_movements UNION ALL SELECT 'inventory', count(*) FROM inventory;
--
-- SELECT count(*) AS bad_sales FROM sales s
-- WHERE s.subtotal <> (SELECT sum(line_total) FROM sale_details d WHERE d.sale_id = s.id);
-- SELECT count(*) AS bad_purchases FROM purchases p
-- WHERE p.subtotal <> (SELECT sum(line_total) FROM purchase_details d WHERE d.purchase_id = p.id);
