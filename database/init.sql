-- 1. Jadual Pengguna (Customer & Operator)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    password VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'customer' CHECK (role IN ('customer', 'operator')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Jadual Menu / Produk (termasuk image_url)
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    image_url TEXT DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE products ADD COLUMN IF NOT EXISTS image_url TEXT DEFAULT '';

-- 3. Jadual Pesanan Pelanggan
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    pickup_time VARCHAR(20) NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Jadual Item Pesanan
CREATE TABLE IF NOT EXISTS order_items (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0)
);

-- 5. Akaun Operator & Customer Contoh (jika belum wujud)
INSERT INTO users (full_name, email, password, role)
VALUES
  ('Kedai Operator', 'operator@smartmart.com', 'operator123', 'operator'),
  ('Ali Customer', 'ali@smartmart.com', 'customer123', 'customer')
ON CONFLICT (email) DO NOTHING;

-- 6. Sample Menu F&B beserta gambar berkualiti
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM products) THEN INSERT INTO products (name, category, price, stock, is_available, image_url) VALUES ('Nasi Lemak Ayam', 'Food', 8.50, 10, TRUE, 'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?auto=format&fit=crop&w=600&q=80'), ('Roti Bakar Kaya', 'Food', 4.00, 15, TRUE, 'https://images.unsplash.com/photo-1584776296944-ab6fb57b0bdd?auto=format&fit=crop&w=600&q=80'), ('Teh Tarik', 'Drinks', 2.50, 20, TRUE, 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?auto=format&fit=crop&w=600&q=80'), ('Fresh Milk', 'Drinks', 4.50, 15, TRUE, 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=600&q=80'), ('Karipap Kentang', 'Snacks', 1.50, 12, TRUE, 'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=600&q=80'); END IF; END $$;
