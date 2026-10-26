const path = require("path");
const { initializeApp, cert, getApps } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

/** Trên Vercel: đọc khóa từ biến môi trường. Trên máy mình: đọc file. */
function loadServiceAccount() {
  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    return JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
  }
  const keyPath = path.resolve(
    __dirname,
    process.env.SERVICE_ACCOUNT_PATH || "./serviceAccountKey.json",
  );
  return require(keyPath);
}

if (getApps().length === 0) {
  initializeApp({ credential: cert(loadServiceAccount()) });
}

const db = getFirestore();
const auth = getAuth();

module.exports = { db, auth };
