// Gán danh sách ảnh cho từng sân, lấy từ thư mục public/images/venues.
// Tên file phải dạng <idSân>-<số>.jpg, ví dụ v909-1.jpg
// Chạy (trong thư mục backend): node scripts/set-venue-images.js
require("dotenv").config();
const fs = require("fs");
const path = require("path");
const { db } = require("../firebase");

const DIR = path.join(__dirname, "..", "public", "images", "venues");
const VALID = /^[a-z0-9]+-\d+\.(jpg|jpeg|png|webp)$/i;

async function main() {
  const all = fs.readdirSync(DIR);
  const files = all.filter((f) => VALID.test(f));

  // Gom ảnh theo id sân: "v909-1.jpg" -> v909
  const byVenue = {};
  for (const f of files) {
    const id = f.slice(0, f.lastIndexOf("-"));
    (byVenue[id] ||= []).push(f);
  }
  const num = (f) => Number(f.match(/-(\d+)\./)[1]);

  const snap = await db.collection("venues").get();
  for (const doc of snap.docs) {
    const images = (byVenue[doc.id] || [])
      .sort((a, b) => num(a) - num(b))
      .map((f) => `/images/venues/${f}`);
    await doc.ref.update({ images });
    console.log(`${doc.id}: ${images.length} ảnh`);
  }

  const skipped = all.filter((f) => !VALID.test(f));
  if (skipped.length) console.log("Bỏ qua vì sai tên:", skipped.join(", "));
}

main()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
