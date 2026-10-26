const path = require("path");
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

const keyPath = path.resolve(
  __dirname,
  process.env.SERVICE_ACCOUNT_PATH || "./serviceAccountKey.json",
);

initializeApp({
  credential: cert(require(keyPath)),
});

const db = getFirestore();
const auth = getAuth();

module.exports = { db, auth };
