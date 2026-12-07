# KOPITIAM AMBO (SmartMart Quick-Order System)

Sistem pesanan pantas (*Quick-Order*) digital untuk operasi F&B (**Kopitiam Ambo**) menggunakan seni bina **3-Tier Containerized Microservices** (Flutter Mobile App, Node.js Express REST API, dan PostgreSQL Database).

## Ciri-Ciri Utama
* **Log Masuk & Daftar Customer (`AuthPage`)**: Pelanggan boleh mendaftar akaun baharu (*Sign Up*) atau log masuk terus ke menu pesanan, manakala operator dihalakan ke panel pengurusan inventori.
* **Paparan Pelanggan**: Katalog menu bergambar, carian, penapis kategori (*All, Food, Drinks, Snacks*), troli dengan *pickup time*, dan perlindungan *Sold-Out Race Condition* (`SELECT ... FOR UPDATE`).
* **Panel Operator**: Tambah/tolak stok (`+` / `-`), ubah harga, tambah menu baharu, dan kemaskini status pesanan (`Pending` -> `Preparing` -> `Ready` -> `Completed`).

## Cara Menjalankan Projek
1. Salin tetapan persekitaran: `cp .env.example .env`
2. Jalankan backend & database: `docker compose up -d --build`
3. Jalankan Flutter: `cd frontend && flutter pub get && flutter run`

## Akaun Demo
* **Operator**: `operator@smartmart.com` | Kata laluan: `operator123`
* **Customer**: `ali@smartmart.com` | Kata laluan: `customer123`

---
*Disahkan melalui GitHub Actions CI/CD & Branch Protection Ruleset.*
