import { readFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const serviceAccount = JSON.parse(
  readFileSync(new URL('./serviceAccountKey.json', import.meta.url), 'utf8')
);

initializeApp({
  credential: cert(serviceAccount),
});

const auth = getAuth();
const db = getFirestore();

const email = 'admin@farmfleet.app';
const password = 'Admin@FarmFleet2026';

let uid;
try {
  const userRecord = await auth.createUser({
    email,
    password,
    displayName: 'FarmFleet Admin',
  });
  uid = userRecord.uid;
} catch (err) {
  if (err?.code === 'auth/email-already-exists') {
    const existing = await auth.getUserByEmail(email);
    uid = existing.uid;
  } else {
    throw err;
  }
}

await db.doc(`users/${uid}`).set(
  {
    name: 'FarmFleet Admin',
    city: 'Faisalabad',
    role: 'admin',
    isActive: true,
    plan: 'free',
    planExpiry: null,
    rating: 0,
    ratingCount: 0,
    ratingSum: 0,
    completedRentals: 0,
    accountType: 'both',
    verified: false,
    notificationPrefs: {
      booking: true,
      payment: true,
      review: true,
      plan: true,
    },
    createdAt: FieldValue.serverTimestamp(),
  },
  { merge: true }
);

await db.doc(`users/${uid}/private/contact`).set(
  {
    email: 'admin@farmfleet.app',
    phone: '03001234567',
  },
  { merge: true }
);

console.log(uid);
console.log('SEEDED OK');
