const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.resolve(__dirname, 'hampers.db');
const db = new sqlite3.Database(dbPath);

const categories = ['Makanan', 'Ibadah', 'Minuman', 'Pecah Belah', 'Pakaian'];
const adjectives = ['Premium', 'Eksklusif', 'Hemat', 'Berkah', 'Mewah', 'Sederhana', 'Spesial'];
const items = ['Kurma', 'Sirup', 'Biskuit', 'Sajadah', 'Tasbih', 'Mukena', 'Sarung', 'Teh', 'Kopi', 'Cangkir'];

db.serialize(() => {
  // Hapus data lama agar bersih (opsional)
  // db.run("DELETE FROM hampers");

  const stmt = db.prepare("INSERT INTO hampers (name, description, price, stock, image_url, category, is_featured) VALUES (?, ?, ?, ?, ?, ?, ?)");
  
  for (let i = 1; i <= 300; i++) {
    const adj = adjectives[Math.floor(Math.random() * adjectives.length)];
    const item = items[Math.floor(Math.random() * items.length)];
    const cat = categories[Math.floor(Math.random() * categories.length)];
    
    const name = `Hampers ${adj} ${item} Vol ${i}`;
    const description = `Paket ${name} yang sangat cocok untuk hadiah Ramadhan dan Idul Fitri. Berisi berbagai macam produk pilihan terbaik.`;
    const price = (Math.floor(Math.random() * 50) + 10) * 10000; // Harga 100rb - 600rb
    const stock = Math.floor(Math.random() * 100) + 5;
    const imageUrl = `https://picsum.photos/seed/${i + 100}/500/500`;
    const isFeatured = i % 10 === 0 ? 1 : 0;

    stmt.run(name, description, price, stock, imageUrl, cat, isFeatured);
  }

  stmt.finalize();
  console.log('300 data hampers berhasil ditambahkan ke database!');
});

db.close();
