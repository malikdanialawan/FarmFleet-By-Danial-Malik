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

// Delete typo single-f admin accounts if they exist
for (const typoEmail of ['admin@farmleet.app', 'admin@armfleet.app']) {
  try {
    const typoUser = await auth.getUserByEmail(typoEmail);
    await auth.deleteUser(typoUser.uid);
  } catch (err) {
    if (err?.code !== 'auth/user-not-found') {
      throw err;
    }
  }
}

let uid;
try {
  const existing = await auth.getUserByEmail(email);
  uid = existing.uid;
  await auth.updateUser(uid, {
    password,
    disabled: false,
  });
} catch (err) {
  if (err?.code === 'auth/user-not-found') {
    const created = await auth.createUser({
      email,
      password,
    });
    uid = created.uid;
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
    createdAt: FieldValue.serverTimestamp(),
    notificationPrefs: {
      booking: true,
      payment: true,
      review: true,
      plan: true,
    },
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

console.log(`FIXED ADMIN uid=${uid} email=${email} password=${password}`);
