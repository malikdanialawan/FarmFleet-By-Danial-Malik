import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  doc,
  getDoc,
  increment,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

const __dirname = dirname(fileURLToPath(import.meta.url));
const rules = readFileSync(resolve(__dirname, '../firestore.rules'), 'utf8');

const emulatorHostEnv = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080';
const [emulatorHost, emulatorPortRaw] = emulatorHostEnv.split(':');
const emulatorPort = Number(emulatorPortRaw || 8080);

let testEnv;

function futureTimestamp(daysAhead = 30) {
  return Timestamp.fromDate(
    new Date(Date.now() + daysAhead * 24 * 60 * 60 * 1000),
  );
}

async function seedUser(uid, overrides = {}) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users', uid), {
      uid,
      name: `User ${uid}`,
      city: 'Sahiwal',
      photoUrl: '',
      accountType: 'both',
      role: 'renter',
      plan: 'free',
      planExpiry: null,
      isActive: true,
      rating: 0,
      ratingCount: 0,
      ratingSum: 0,
      completedRentals: 0,
      verified: false,
      authMethod: 'phone',
      notificationPrefs: {
        booking: true,
        payment: true,
        review: true,
        plan: true,
      },
      createdAt: Timestamp.now(),
      ...overrides,
    });
  });
}

async function seedActiveEquipment(eqId, ownerId, overrides = {}) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'equipment', eqId), {
      ownerId,
      ownerName: 'Tariq Mahmood',
      title: 'Massey Ferguson 385',
      category: 'tractor',
      description: 'Well maintained 85 HP tractor',
      ratePerDay: 8000,
      ratePerAcre: 3000,
      ratePerHour: 2000,
      operatorAvailable: true,
      operatorFeePerDay: 2000,
      depositAmount: 5000,
      city: 'Sahiwal',
      lat: 30.6682,
      lng: 73.1114,
      photos: ['https://res.cloudinary.com/demo/image/upload/v1/tractor1.jpg'],
      specs: { hp: 85, modelYear: 2023, fuel: 'diesel' },
      isAvailable: true,
      status: 'active',
      approved: true,
      isFeatured: false,
      viewCount: 0,
      blockedRanges: [],
      bookedRanges: [],
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
      ...overrides,
    });
  });
}

function validEquipmentPayload(ownerId, overrides = {}) {
  return {
    ownerId,
    ownerName: 'Tariq Mahmood',
    title: 'Massey Ferguson 385',
    category: 'tractor',
    description: '85 HP tractor ready for field work',
    ratePerDay: 8000,
    operatorAvailable: true,
    operatorFeePerDay: 1500,
    depositAmount: 5000,
    city: 'Sahiwal',
    lat: 30.6682,
    lng: 73.1114,
    photos: ['https://res.cloudinary.com/demo/image/upload/v1/p1.jpg'],
    specs: { hp: 85 },
    isAvailable: true,
    status: 'active',
    approved: true,
    isFeatured: false,
    viewCount: 0,
    blockedRanges: [],
    bookedRanges: [],
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

function validBookingCreatePayload({
  equipmentId,
  renterId,
  ownerId,
  overrides = {},
}) {
  // Equipment defaults: ratePerDay=8000, operatorFeePerDay=2000
  // days=3, quantity=3, withOperator=true, transportCost=1500
  // totalCost = 8000 * 3 + 1500 + 2000 * 3 = 31500
  // Free owner commissionRate = 0.05 -> commissionAmount = 1575
  const start = Timestamp.fromDate(new Date('2026-07-10T00:00:00Z'));
  const end = Timestamp.fromDate(new Date('2026-07-12T00:00:00Z'));
  return {
    equipmentId,
    equipmentTitle: 'Massey Ferguson 385',
    equipmentPhoto: 'https://res.cloudinary.com/demo/image/upload/v1/tractor1.jpg',
    renterId,
    renterName: 'Bilal Ahmed',
    ownerId,
    ownerName: 'Tariq Mahmood',
    status: 'requested',
    startDate: start,
    endDate: end,
    days: 3,
    rateBasis: 'day',
    quantity: 3,
    withOperator: true,
    transportCost: 1500,
    depositAmount: 5000,
    advanceAmount: 5000,
    totalCost: 31500,
    paymentMethod: 'cash',
    paymentStatus: 'unpaid',
    commissionRate: 0.05,
    commissionAmount: 1575,
    commissionPaid: false,
    referenceId: 'FF-4821',
    pickupNote: 'Near canal bridge',
    pickupPhotos: [],
    returnPhotos: [],
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

describe('FarmFleet Firestore Security Rules', () => {
  beforeAll(async () => {
    testEnv = await initializeTestEnvironment({
      projectId: 'demo-farmfleet',
      firestore: {
        rules,
        host: emulatorHost,
        port: emulatorPort,
      },
    });
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  afterAll(async () => {
    await testEnv.cleanup();
  });

  it('a. prevents users from escalating role, plan, planExpiry, verified, or ratingSum on create or update', async () => {
    const aliceDb = testEnv.authenticatedContext('alice').firestore();

    // Create with verified: true must be denied
    await assertFails(
      setDoc(doc(aliceDb, 'users', 'alice'), {
        uid: 'alice',
        name: 'Alice',
        city: 'Lahore',
        photoUrl: '',
        accountType: 'renter',
        role: 'renter',
        plan: 'free',
        planExpiry: null,
        isActive: true,
        rating: 0,
        ratingCount: 0,
        ratingSum: 0,
        completedRentals: 0,
        verified: true,
        authMethod: 'phone',
        createdAt: serverTimestamp(),
      }),
    );

    // Valid user creation succeeds
    await assertSucceeds(
      setDoc(doc(aliceDb, 'users', 'alice'), {
        uid: 'alice',
        name: 'Alice',
        city: 'Lahore',
        photoUrl: '',
        accountType: 'renter',
        role: 'renter',
        plan: 'free',
        planExpiry: null,
        isActive: true,
        rating: 0,
        ratingCount: 0,
        ratingSum: 0,
        completedRentals: 0,
        verified: false,
        authMethod: 'phone',
        notificationPrefs: {
          booking: true,
          payment: true,
          review: true,
          plan: true,
        },
        createdAt: serverTimestamp(),
      }),
    );

    // Updating each locked field by self is denied
    await assertFails(updateDoc(doc(aliceDb, 'users', 'alice'), { role: 'admin' }));
    await assertFails(updateDoc(doc(aliceDb, 'users', 'alice'), { plan: 'pro' }));
    await assertFails(
      updateDoc(doc(aliceDb, 'users', 'alice'), { planExpiry: futureTimestamp(30) }),
    );
    await assertFails(updateDoc(doc(aliceDb, 'users', 'alice'), { verified: true }));
    await assertFails(updateDoc(doc(aliceDb, 'users', 'alice'), { ratingSum: 25 }));

    // Updating normal profile fields succeeds
    await assertSucceeds(
      updateDoc(doc(aliceDb, 'users', 'alice'), {
        name: 'Alice Khan',
        city: 'Multan',
      }),
    );
  });

  it('b. enforces equipment slot and photo limits for Free vs Plus users', async () => {
    await seedUser('freeOwner', { plan: 'free', planExpiry: null });
    await seedUser('plusOwner', {
      plan: 'plus',
      planExpiry: futureTimestamp(30),
    });

    const freeDb = testEnv.authenticatedContext('freeOwner').firestore();
    const plusDb = testEnv.authenticatedContext('plusOwner').firestore();

    // Free user: slot 3 allowed, slot 4 denied
    await assertSucceeds(
      setDoc(
        doc(freeDb, 'equipment', 'freeOwner_3'),
        validEquipmentPayload('freeOwner'),
      ),
    );
    await assertFails(
      setDoc(
        doc(freeDb, 'equipment', 'freeOwner_4'),
        validEquipmentPayload('freeOwner'),
      ),
    );

    // Free user: 4 photos denied (photoLimit(free) == 3)
    await assertFails(
      setDoc(
        doc(freeDb, 'equipment', 'freeOwner_1'),
        validEquipmentPayload('freeOwner', {
          photos: [
            'https://res.cloudinary.com/demo/image/upload/v1/1.jpg',
            'https://res.cloudinary.com/demo/image/upload/v1/2.jpg',
            'https://res.cloudinary.com/demo/image/upload/v1/3.jpg',
            'https://res.cloudinary.com/demo/image/upload/v1/4.jpg',
          ],
        }),
      ),
    );

    // Plus user (unexpired): slot 4 allowed
    await assertSucceeds(
      setDoc(
        doc(plusDb, 'equipment', 'plusOwner_4'),
        validEquipmentPayload('plusOwner'),
      ),
    );
  });

  it('c. verifies booking totalCost and owner-plan commissionRate on create', async () => {
    await seedUser('ownerFree', { plan: 'free', planExpiry: null });
    await seedUser('renterOne');
    await seedActiveEquipment('ownerFree_1', 'ownerFree');

    const renterDb = testEnv.authenticatedContext('renterOne').firestore();

    // Tampered totalCost (e.g. Rs. 5,000 instead of Rs. 31,500) -> denied
    await assertFails(
      setDoc(
        doc(renterDb, 'bookings', 'bkTamperedCost'),
        validBookingCreatePayload({
          equipmentId: 'ownerFree_1',
          renterId: 'renterOne',
          ownerId: 'ownerFree',
          overrides: {
            totalCost: 5000,
            commissionAmount: 250,
          },
        }),
      ),
    );

    // Tampered commissionRate = 0 -> denied
    await assertFails(
      setDoc(
        doc(renterDb, 'bookings', 'bkZeroCommission'),
        validBookingCreatePayload({
          equipmentId: 'ownerFree_1',
          renterId: 'renterOne',
          ownerId: 'ownerFree',
          overrides: {
            commissionRate: 0,
            commissionAmount: 0,
          },
        }),
      ),
    );

    // Exact totalCost + commissionRate + atomic notification in same batch -> allowed
    const batch = writeBatch(renterDb);
    batch.set(
      doc(renterDb, 'bookings', 'bkValid'),
      validBookingCreatePayload({
        equipmentId: 'ownerFree_1',
        renterId: 'renterOne',
        ownerId: 'ownerFree',
      }),
    );
    batch.set(doc(collection(renterDb, 'users', 'ownerFree', 'notifications')), {
      fromUid: 'renterOne',
      title: 'New booking request',
      body: 'Bilal requested Massey Ferguson 385',
      type: 'booking_request',
      bookingId: 'bkValid',
      deepLink: '/bookings/bkValid',
      read: false,
      createdAt: serverTimestamp(),
    });
    await assertSucceeds(batch.commit());
  });

  it('d. enforces booking state machine transitions and succeeds on full happy path', async () => {
    await seedUser('ownerOne');
    await seedUser('renterOne');
    await seedActiveEquipment('ownerOne_1', 'ownerOne');

    const renterDb = testEnv.authenticatedContext('renterOne').firestore();
    const ownerDb = testEnv.authenticatedContext('ownerOne').firestore();
    const bookingId = 'bkLifecycle';

    // 1. Renter creates requested booking
    await assertSucceeds(
      setDoc(
        doc(renterDb, 'bookings', bookingId),
        validBookingCreatePayload({
          equipmentId: 'ownerOne_1',
          renterId: 'renterOne',
          ownerId: 'ownerOne',
        }),
      ),
    );

    // Renter cannot accept
    await assertFails(
      updateDoc(doc(renterDb, 'bookings', bookingId), {
        status: 'accepted',
        acceptedAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );

    // 2. Owner can accept (+ notification in same batch)
    const acceptBatch = writeBatch(ownerDb);
    acceptBatch.update(doc(ownerDb, 'bookings', bookingId), {
      status: 'accepted',
      acceptedAt: serverTimestamp(),
      ownerPhone: '923001112233',
      updatedAt: serverTimestamp(),
    });
    acceptBatch.set(
      doc(collection(ownerDb, 'users', 'renterOne', 'notifications')),
      {
        fromUid: 'ownerOne',
        title: 'Booking accepted',
        body: 'Your tractor booking was accepted',
        type: 'booking_accepted',
        bookingId,
        deepLink: `/bookings/${bookingId}`,
        read: false,
        createdAt: serverTimestamp(),
      },
    );
    await assertSucceeds(acceptBatch.commit());

    // Renter cannot confirm return while status is 'accepted' (before 'returned-pending')
    await assertFails(
      updateDoc(doc(renterDb, 'bookings', bookingId), {
        status: 'completed',
        completedAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );

    // 3. Owner starts booking (accepted -> ongoing)
    await assertSucceeds(
      updateDoc(doc(ownerDb, 'bookings', bookingId), {
        status: 'ongoing',
        startedAt: serverTimestamp(),
        pickupPhotos: ['https://res.cloudinary.com/demo/image/upload/v1/pick.jpg'],
        updatedAt: serverTimestamp(),
      }),
    );

    // Renter still cannot confirm return while 'ongoing'
    await assertFails(
      updateDoc(doc(renterDb, 'bookings', bookingId), {
        status: 'completed',
        completedAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );

    // 4. Owner marks returned (ongoing -> returned-pending)
    await assertSucceeds(
      updateDoc(doc(ownerDb, 'bookings', bookingId), {
        status: 'returned-pending',
        returnedAt: serverTimestamp(),
        returnPhotos: ['https://res.cloudinary.com/demo/image/upload/v1/ret.jpg'],
        updatedAt: serverTimestamp(),
      }),
    );

    // Owner cannot complete (returned-pending -> completed is renter-only)
    await assertFails(
      updateDoc(doc(ownerDb, 'bookings', bookingId), {
        status: 'completed',
        completedAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );

    // 5. Renter completes in ONE batch: booking completed + both users completedRentals + notification
    const completeBatch = writeBatch(renterDb);
    completeBatch.update(doc(renterDb, 'bookings', bookingId), {
      status: 'completed',
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
    completeBatch.update(doc(renterDb, 'users', 'renterOne'), {
      completedRentals: increment(1),
      lastCountedBooking: bookingId,
    });
    completeBatch.update(doc(renterDb, 'users', 'ownerOne'), {
      completedRentals: increment(1),
      lastCountedBooking: bookingId,
    });
    completeBatch.set(
      doc(collection(renterDb, 'users', 'ownerOne', 'notifications')),
      {
        fromUid: 'renterOne',
        title: 'Rental completed',
        body: 'Renter confirmed machine return',
        type: 'booking_completed',
        bookingId,
        deepLink: `/bookings/${bookingId}`,
        read: false,
        createdAt: serverTimestamp(),
      },
    );
    await assertSucceeds(completeBatch.commit());

    const ownerAfter = await getDoc(doc(ownerDb, 'users', 'ownerOne'));
    const renterAfter = await getDoc(doc(renterDb, 'users', 'renterOne'));
    expect(ownerAfter.data().completedRentals).toBe(1);
    expect(renterAfter.data().completedRentals).toBe(1);
  });

  it('e. denies strangers from reading a booking or its chat messages', async () => {
    await seedUser('ownerOne');
    await seedUser('renterOne');
    await seedUser('stranger');
    await seedActiveEquipment('ownerOne_1', 'ownerOne');

    const renterDb = testEnv.authenticatedContext('renterOne').firestore();
    const strangerDb = testEnv.authenticatedContext('stranger').firestore();

    await assertSucceeds(
      setDoc(
        doc(renterDb, 'bookings', 'bkPrivate'),
        validBookingCreatePayload({
          equipmentId: 'ownerOne_1',
          renterId: 'renterOne',
          ownerId: 'ownerOne',
        }),
      ),
    );
    await assertSucceeds(
      setDoc(doc(renterDb, 'bookings', 'bkPrivate', 'messages', 'msg1'), {
        fromUid: 'renterOne',
        text: 'Assalam o Alaikum, when can I pick up?',
        createdAt: serverTimestamp(),
      }),
    );

    // Booking party can read
    await assertSucceeds(getDoc(doc(renterDb, 'bookings', 'bkPrivate')));
    await assertSucceeds(
      getDoc(doc(renterDb, 'bookings', 'bkPrivate', 'messages', 'msg1')),
    );

    // Stranger cannot read booking or messages
    await assertFails(getDoc(doc(strangerDb, 'bookings', 'bkPrivate')));
    await assertFails(
      getDoc(doc(strangerDb, 'bookings', 'bkPrivate', 'messages', 'msg1')),
    );
  });

  it('f. enforces review rules: denied before completion, allowed after, duplicate denied, tampered ratingSum denied', async () => {
    await seedUser('ownerOne');
    await seedUser('renterOne');
    await seedActiveEquipment('ownerOne_1', 'ownerOne');

    const renterDb = testEnv.authenticatedContext('renterOne').firestore();
    const ownerDb = testEnv.authenticatedContext('ownerOne').firestore();

    await assertSucceeds(
      setDoc(
        doc(renterDb, 'bookings', 'bkRev'),
        validBookingCreatePayload({
          equipmentId: 'ownerOne_1',
          renterId: 'renterOne',
          ownerId: 'ownerOne',
        }),
      ),
    );

    const reviewId = 'bkRev_renterOne';

    // 1. Denied before completion (status == 'requested')
    await assertFails(
      setDoc(doc(renterDb, 'reviews', reviewId), {
        bookingId: 'bkRev',
        equipmentId: 'ownerOne_1',
        fromUserId: 'renterOne',
        toUserId: 'ownerOne',
        rating: 5,
        comment: 'Great machine',
        hidden: false,
        createdAt: serverTimestamp(),
      }),
    );

    // Fast-forward booking to 'completed'
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(doc(ctx.firestore(), 'bookings', 'bkRev'), {
        status: 'completed',
      });
    });

    // 2. Tampered ratingSum update (review rating is 3, user ratingSum incremented by 5) -> denied
    const badRatingBatch = writeBatch(renterDb);
    badRatingBatch.set(doc(renterDb, 'reviews', reviewId), {
      bookingId: 'bkRev',
      equipmentId: 'ownerOne_1',
      fromUserId: 'renterOne',
      toUserId: 'ownerOne',
      rating: 3,
      hidden: false,
      createdAt: serverTimestamp(),
    });
    badRatingBatch.update(doc(renterDb, 'users', 'ownerOne'), {
      ratingSum: increment(5),
      ratingCount: increment(1),
      lastReviewId: reviewId,
    });
    await assertFails(badRatingBatch.commit());

    // 3. Valid review + matching ratingSum/ratingCount/lastReviewId in one batch -> allowed
    const goodBatch = writeBatch(renterDb);
    goodBatch.set(doc(renterDb, 'reviews', reviewId), {
      bookingId: 'bkRev',
      equipmentId: 'ownerOne_1',
      fromUserId: 'renterOne',
      toUserId: 'ownerOne',
      rating: 4,
      comment: 'Reliable tractor and punctual handover',
      hidden: false,
      createdAt: serverTimestamp(),
    });
    goodBatch.update(doc(renterDb, 'users', 'ownerOne'), {
      ratingSum: increment(4),
      ratingCount: increment(1),
      lastReviewId: reviewId,
    });
    await assertSucceeds(goodBatch.commit());

    const ownerSnap = await getDoc(doc(ownerDb, 'users', 'ownerOne'));
    expect(ownerSnap.data().ratingSum).toBe(4);
    expect(ownerSnap.data().ratingCount).toBe(1);

    // 4. Duplicate review on the same booking by the same user -> denied
    await assertFails(
      setDoc(doc(renterDb, 'reviews', reviewId), {
        bookingId: 'bkRev',
        equipmentId: 'ownerOne_1',
        fromUserId: 'renterOne',
        toUserId: 'ownerOne',
        rating: 5,
        hidden: false,
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('g. denies writing a booking notification to a user who is not a party to the booking', async () => {
    await seedUser('ownerOne');
    await seedUser('renterOne');
    await seedUser('bystander');
    await seedActiveEquipment('ownerOne_1', 'ownerOne');

    const renterDb = testEnv.authenticatedContext('renterOne').firestore();

    await assertSucceeds(
      setDoc(
        doc(renterDb, 'bookings', 'bkNotif'),
        validBookingCreatePayload({
          equipmentId: 'ownerOne_1',
          renterId: 'renterOne',
          ownerId: 'ownerOne',
        }),
      ),
    );

    // Notification to bystander (not a party to bkNotif) -> denied
    await assertFails(
      setDoc(doc(renterDb, 'users', 'bystander', 'notifications', 'n1'), {
        fromUid: 'renterOne',
        title: 'Spam alert',
        body: 'Unrelated notification',
        type: 'booking_request',
        bookingId: 'bkNotif',
        deepLink: '/bookings/bkNotif',
        read: false,
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('h. prevents a normal user from changing paymentRequest status while allowing admin', async () => {
    await seedUser('ownerOne');
    await seedUser('adminUser', { role: 'admin' });

    const ownerDb = testEnv.authenticatedContext('ownerOne').firestore();
    const adminDb = testEnv.authenticatedContext('adminUser').firestore();

    await assertSucceeds(
      setDoc(doc(ownerDb, 'paymentRequests', 'pr1'), {
        userId: 'ownerOne',
        requestedPlan: 'plus',
        amount: 1500,
        method: 'jazzcash',
        transactionId: 'JC88990011',
        status: 'pending',
        reviewedBy: null,
        adminNote: '',
        createdAt: serverTimestamp(),
      }),
    );

    // Normal user cannot approve their own paymentRequest
    await assertFails(
      updateDoc(doc(ownerDb, 'paymentRequests', 'pr1'), {
        status: 'approved',
      }),
    );

    // Admin can approve paymentRequest
    await assertSucceeds(
      updateDoc(doc(adminDb, 'paymentRequests', 'pr1'), {
        status: 'approved',
        reviewedBy: 'adminUser',
        reviewedAt: serverTimestamp(),
        adminNote: 'Verified JazzCash receipt',
      }),
    );
  });

  it('i. protects users/{uid}/private/contact from other users while allowing self and admin', async () => {
    await seedUser('alice');
    await seedUser('bob');
    await seedUser('adminUser', { role: 'admin' });

    const aliceDb = testEnv.authenticatedContext('alice').firestore();
    const bobDb = testEnv.authenticatedContext('bob').firestore();
    const adminDb = testEnv.authenticatedContext('adminUser').firestore();

    await assertSucceeds(
      setDoc(doc(aliceDb, 'users', 'alice', 'private', 'contact'), {
        email: 'alice@example.com',
        phone: '923001234567',
        updatedAt: serverTimestamp(),
      }),
    );

    // Another user (bob) cannot read alice's private/contact
    await assertFails(
      getDoc(doc(bobDb, 'users', 'alice', 'private', 'contact')),
    );

    // Self and admin can read alice's private/contact
    await assertSucceeds(
      getDoc(doc(aliceDb, 'users', 'alice', 'private', 'contact')),
    );
    await assertSucceeds(
      getDoc(doc(adminDb, 'users', 'alice', 'private', 'contact')),
    );
  });

  it('j. allows a non-owner to increment viewCount by +1 only and blocks any other mutation', async () => {
    await seedUser('ownerOne');
    await seedUser('visitor');
    await seedActiveEquipment('ownerOne_1', 'ownerOne', { viewCount: 10 });

    const visitorDb = testEnv.authenticatedContext('visitor').firestore();

    // Incrementing by +1 alone succeeds
    await assertSucceeds(
      updateDoc(doc(visitorDb, 'equipment', 'ownerOne_1'), {
        viewCount: increment(1),
      }),
    );

    // Incrementing by +2 fails
    await assertFails(
      updateDoc(doc(visitorDb, 'equipment', 'ownerOne_1'), {
        viewCount: increment(2),
      }),
    );

    // Incrementing viewCount by +1 alongside another field fails
    await assertFails(
      updateDoc(doc(visitorDb, 'equipment', 'ownerOne_1'), {
        viewCount: increment(1),
        title: 'Hacked title',
      }),
    );
  });
});
