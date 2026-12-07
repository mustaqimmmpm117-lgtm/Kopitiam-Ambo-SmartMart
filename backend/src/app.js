const express = require('express');
const cors = require('cors');
const { getPool } = require('./db');
const {
  validateOrderInput,
  checkItemAvailability,
  calculateOrderTotal,
} = require('./utils/orderLogic');

const app = express();
app.use(cors());
app.use(express.json());

// 1. Health Check
app.get('/health', async (_req, res) => {
  try {
    await getPool().query('SELECT 1');
    res.status(200).json({ status: 'ok', database: 'connected' });
  } catch (err) {
    res.status(503).json({ status: 'error', database: 'disconnected', message: err.message });
  }
});

// 2. Sign Up Customer
app.post('/api/auth/register', async (req, res) => {
  try {
    const { full_name, email, password } = req.body;
    if (!full_name || !email || !password) {
      return res.status(400).json({ error: 'Nama penuh, email dan kata laluan wajib diisi.' });
    }
    if (String(password).length < 6) {
      return res.status(400).json({ error: 'Kata laluan mesti sekurang-kurangnya 6 aksara.' });
    }

    const cleanEmail = String(email).trim().toLowerCase();
    const exists = await getPool().query('SELECT id FROM users WHERE email = $1', [cleanEmail]);
    if (exists.rows.length > 0) {
      return res.status(409).json({ error: 'Email sudah berdaftar. Sila log masuk.' });
    }

    const created = await getPool().query(
      'INSERT INTO users (full_name, email, password, role) VALUES ($1, $2, $3, $4) RETURNING id, full_name, email, role',
      [String(full_name).trim(), cleanEmail, String(password), 'customer']
    );
    res.status(201).json(created.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 3. Login (Operator & Customer)
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'Sila masukkan email dan kata laluan.' });
    }

    const cleanEmail = String(email).trim().toLowerCase();
    const result = await getPool().query(
      'SELECT id, full_name, email, role FROM users WHERE email = $1 AND password = $2',
      [cleanEmail, String(password)]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Email atau kata laluan tidak sah.' });
    }

    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 4. Senarai Menu / Produk
app.get('/api/products', async (req, res) => {
  try {
    const { search, category } = req.query;
    const conditions = [];
    const params = [];

    if (search) {
      params.push(`%${search}%`);
      conditions.push(`LOWER(name) LIKE LOWER($${params.length})`);
    }
    if (category && category !== 'All') {
      params.push(category);
      conditions.push(`category = $${params.length}`);
    }

    const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
    const result = await getPool().query(
      `SELECT id, name, category, price::float, stock, is_available, COALESCE(image_url, '') AS image_url FROM products ${whereClause} ORDER BY id ASC`,
      params
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 5. Tambah Menu Baharu (Operator)
app.post('/api/products', async (req, res) => {
  try {
    const { name, category, price, stock, image_url } = req.body;
    if (!name || !category || price === undefined || stock === undefined) {
      return res.status(400).json({ error: 'Nama, kategori, harga dan stok wajib diisi.' });
    }

    const numPrice = Number(price);
    const numStock = Number(stock);
    if (Number.isNaN(numPrice) || numPrice < 0 || !Number.isInteger(numStock) || numStock < 0) {
      return res.status(400).json({ error: 'Harga dan stok mestilah nombor positif yang sah.' });
    }

    const defaultImg = 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80';
    const finalImg = image_url && String(image_url).trim() ? String(image_url).trim() : defaultImg;

    const inserted = await getPool().query(
      `INSERT INTO products (name, category, price, stock, is_available, image_url)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING id, name, category, price::float, stock, is_available, image_url`,
      [String(name).trim(), String(category).trim(), numPrice, numStock, numStock > 0, finalImg]
    );
    res.status(201).json(inserted.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 6. Kemaskini Harga, Stok & Availability (Operator)
app.patch('/api/products/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const existing = await getPool().query('SELECT * FROM products WHERE id = $1', [id]);
    if (existing.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    const current = existing.rows[0];
    const nextName = req.body.name !== undefined ? String(req.body.name).trim() : current.name;
    const nextCategory = req.body.category !== undefined ? String(req.body.category).trim() : current.category;
    const nextPrice = req.body.price !== undefined ? Number(req.body.price) : Number(current.price);
    const nextStock = req.body.stock !== undefined ? Number(req.body.stock) : Number(current.stock);
    const nextImg = req.body.image_url !== undefined ? String(req.body.image_url).trim() : current.image_url;

    if (Number.isNaN(nextPrice) || nextPrice < 0 || Number.isNaN(nextStock) || nextStock < 0) {
      return res.status(400).json({ error: 'Harga dan stok tidak boleh negatif.' });
    }

    const nextAvailable =
      req.body.is_available !== undefined ? Boolean(req.body.is_available) : nextStock > 0;

    const updated = await getPool().query(
      `UPDATE products
       SET name = $1, category = $2, price = $3, stock = $4, is_available = $5, image_url = $6
       WHERE id = $7
       RETURNING id, name, category, price::float, stock, is_available, COALESCE(image_url, '') AS image_url`,
      [nextName, nextCategory, nextPrice, nextStock, nextAvailable, nextImg, id]
    );
    res.json(updated.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Kekalkan endpoint lama supaya keserasian 100% terjamin
app.patch('/api/products/:id/availability', async (req, res) => {
  try {
    const { id } = req.params;
    const { is_available, stock } = req.body;
    const existing = await getPool().query('SELECT * FROM products WHERE id = $1', [id]);
    if (existing.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }
    const nextStock = stock !== undefined ? Number(stock) : existing.rows[0].stock;
    const nextAvailable = is_available !== undefined ? Boolean(is_available) : nextStock > 0;
    const updated = await getPool().query(
      'UPDATE products SET is_available = $1, stock = $2 WHERE id = $3 RETURNING id, name, category, price::float, stock, is_available, COALESCE(image_url, \'\') AS image_url',
      [nextAvailable, nextStock, id]
    );
    res.json(updated.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 7. Buat Pesanan (Dengan Kawalan Sold-Out Race Condition)
app.post('/api/orders', async (req, res) => {
  const validation = validateOrderInput(req.body);
  if (!validation.valid) {
    return res.status(400).json({ error: validation.error });
  }

  const { customer_name, pickup_time, items } = req.body;
  const client = await getPool().connect();

  try {
    await client.query('BEGIN');

    const pricedItems = [];
    for (const item of items) {
      const productRes = await client.query(
        'SELECT id, name, price::float, stock, is_available FROM products WHERE id = $1 FOR UPDATE',
        [item.product_id]
      );
      const product = productRes.rows[0];
      const check = checkItemAvailability(product, item.quantity);

      if (!check.ok) {
        await client.query('ROLLBACK');
        return res.status(409).json({ error: check.reason });
      }

      const newStock = product.stock - item.quantity;
      const newAvail = newStock > 0 ? product.is_available : false;

      await client.query(
        'UPDATE products SET stock = $1, is_available = $2 WHERE id = $3',
        [newStock, newAvail, product.id]
      );

      pricedItems.push({
        product_id: product.id,
        quantity: item.quantity,
        unit_price: product.price,
      });
    }

    const totalAmount = calculateOrderTotal(pricedItems);

    const orderRes = await client.query(
      'INSERT INTO orders (customer_name, pickup_time, total_amount, status) VALUES ($1, $2, $3, $4) RETURNING *',
      [customer_name.trim(), pickup_time, totalAmount, 'Pending']
    );
    const order = orderRes.rows[0];

    for (const item of pricedItems) {
      await client.query(
        'INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES ($1, $2, $3, $4)',
        [order.id, item.product_id, item.quantity, item.unit_price]
      );
    }

    await client.query('COMMIT');
    res.status(201).json({ ...order, total_amount: Number(order.total_amount), items: pricedItems });
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(500).json({ error: err.message });
  } finally {
    client.release();
  }
});

// 8. Senarai Pesanan
app.get('/api/orders', async (_req, res) => {
  try {
    const result = await getPool().query(
      `SELECT o.id, o.customer_name, o.pickup_time, o.total_amount::float, o.status, o.created_at,
              COALESCE(json_agg(
                json_build_object(
                  'product_id', oi.product_id,
                  'product_name', p.name,
                  'quantity', oi.quantity,
                  'unit_price', oi.unit_price::float
                )
              ) FILTER (WHERE oi.id IS NOT NULL), '[]') AS items
       FROM orders o
       LEFT JOIN order_items oi ON o.id = oi.order_id
       LEFT JOIN products p ON oi.product_id = p.id
       GROUP BY o.id
       ORDER BY o.created_at DESC`
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 9. Kemaskini Status Pesanan
app.patch('/api/orders/:id/status', async (req, res) => {
  const allowed = ['Pending', 'Preparing', 'Ready', 'Completed', 'Cancelled'];
  const { status } = req.body;
  if (!allowed.includes(status)) {
    return res.status(400).json({ error: `Status must be one of: ${allowed.join(', ')}` });
  }

  try {
    const updated = await getPool().query(
      'UPDATE orders SET status = $1 WHERE id = $2 RETURNING id, customer_name, pickup_time, total_amount::float, status',
      [status, req.params.id]
    );
    if (updated.rows.length === 0) {
      return res.status(404).json({ error: 'Order not found' });
    }
    res.json(updated.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = app;

