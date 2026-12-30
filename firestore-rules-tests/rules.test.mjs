import { readFileSync } from 'node:fs';
import { before, after, beforeEach, describe, test } from 'node:test';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  runTransaction,
  setDoc,
  Timestamp,
  updateDoc,
  where,
} from 'firebase/firestore';

const PROJECT_ID = 'demo-tutor-finder';

const [EMULATOR_HOST, EMULATOR_PORT] = (() => {
  const raw = process.env.FIRESTORE_EMULATOR_HOST;
  if (!raw) {
    return ['127.0.0.1', 8080];
  }
  const separator = raw.lastIndexOf(':');
  if (separator === -1) {
    return [raw, 8080];
  }
  return [raw.slice(0, separator), Number(raw.slice(separator + 1))];
})();

let testEnv;

before(async () => {
  const rules = readFileSync(
    new URL('../firestore.rules', import.meta.url),
    'utf8',
  );

  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      host: EMULATOR_HOST,
      port: EMULATOR_PORT,
      rules,
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

after(async () => {
  if (testEnv) {
    await testEnv.cleanup();
  }
});

function authedDb(uid, email = `${uid}@example.com`) {
  return testEnv.authenticatedContext(uid, { email }).firestore();
}

function unauthedDb() {
  return testEnv.unauthenticatedContext().firestore();
}

function userProfile(id, overrides = {}) {
  return {
    id,
    name: 'Test User',
    email: `${id}@example.com`,
    role: 'student',
    photoUrl: null,
    ...overrides,
  };
}

function tutorProfile(userId, overrides = {}) {
  return {
    userId,
    name: 'Test Tutor',
    bio: 'A test tutor profile',
    educationStatus: 'graduated',
    school: 'Test University',
    fieldOfStudy: 'Computer Science',
    subjectIds: ['mathematics'],
    pricePerHour: 250,
    availability: ['Monday', 'Wednesday'],
    ratingAverage: 0,
    ratingCount: 0,
    photoUrl: null,
    ...overrides,
  };
}

function bookingData(id, overrides = {}) {
  return {
    id,
    requestedById: 'student-1',
    studentName: 'Student One',
    tutorId: 'tutor-1',
    subjectId: 'mathematics',
    start: Timestamp.fromDate(new Date('2026-12-30T10:00:00.000Z')),
    durationMinutes: 60,
    status: 'pending',
    createdAt: Timestamp.fromDate(new Date('2026-12-29T08:00:00.000Z')),
    ...overrides,
  };
}

function reviewData(bookingId, overrides = {}) {
  return {
    id: `review-${bookingId}`,
    bookingId,
    reviewerId: 'student-1',
    reviewerName: 'Student One',
    tutorId: 'tutor-1',
    rating: 5,
    comment: 'Clear explanations and very patient.',
    createdAt: Timestamp.fromDate(new Date('2026-12-30T12:00:00.000Z')),
    ...overrides,
  };
}

async function seedDocument(path, data) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), data);
  });
}

describe('users/{userId}', () => {
  test('authenticated user can create and read their own user document', async () => {
    const db = authedDb('user-1');
    const ref = doc(db, 'users/user-1');

    await assertSucceeds(setDoc(ref, userProfile('user-1')));
    await assertSucceeds(getDoc(ref));
  });

  test('authenticated user can create own document with parent or tutor role and photoUrl', async () => {
    const parentDb = authedDb('parent-1');
    await assertSucceeds(
      setDoc(
        doc(parentDb, 'users/parent-1'),
        userProfile('parent-1', {
          role: 'parent',
          photoUrl: 'https://example.com/parent.png',
        }),
      ),
    );

    const tutorDb = authedDb('tutor-1');
    await assertSucceeds(
      setDoc(
        doc(tutorDb, 'users/tutor-1'),
        userProfile('tutor-1', { role: 'tutor' }),
      ),
    );
  });

  test('user can update permitted fields (name and photoUrl) on their own document', async () => {
    await seedDocument(
      'users/user-1',
      userProfile('user-1', { photoUrl: 'https://example.com/old.png' }),
    );
    const db = authedDb('user-1');

    await assertSucceeds(
      updateDoc(doc(db, 'users/user-1'), {
        name: 'Updated Name',
        photoUrl: 'https://example.com/new.png',
      }),
    );

    await assertSucceeds(
      updateDoc(doc(db, 'users/user-1'), {
        photoUrl: null,
      }),
    );
  });

  test('unauthenticated user cannot read, create, update, or delete user documents', async () => {
    await seedDocument('users/user-1', userProfile('user-1'));
    const db = unauthedDb();

    await assertFails(getDoc(doc(db, 'users/user-1')));
    await assertFails(setDoc(doc(db, 'users/anon'), userProfile('anon')));
    await assertFails(updateDoc(doc(db, 'users/user-1'), { name: 'Hacked' }));
    await assertFails(deleteDoc(doc(db, 'users/user-1')));
  });

  test('user cannot read, create, update, or delete another user document', async () => {
    await seedDocument('users/user-2', userProfile('user-2'));
    const db = authedDb('user-1');

    await assertFails(getDoc(doc(db, 'users/user-2')));
    await assertFails(setDoc(doc(db, 'users/user-3'), userProfile('user-3')));
    await assertFails(updateDoc(doc(db, 'users/user-2'), { name: 'Hacked' }));
    await assertFails(deleteDoc(doc(db, 'users/user-2')));
  });

  test('user cannot delete their own user document', async () => {
    await seedDocument('users/user-1', userProfile('user-1'));
    const db = authedDb('user-1');

    await assertFails(deleteDoc(doc(db, 'users/user-1')));
  });

  test('user cannot create own document with invalid schema or mismatched fields', async () => {
    const db = authedDb('user-1');
    const ref = doc(db, 'users/user-1');

    await assertFails(setDoc(ref, userProfile('user-1', { id: 'other-id' })));
    await assertFails(
      setDoc(ref, userProfile('user-1', { email: 'wrong@example.com' })),
    );
    await assertFails(setDoc(ref, userProfile('user-1', { role: 'admin' })));
    await assertFails(setDoc(ref, userProfile('user-1', { photoUrl: 123 })));
    await assertFails(
      setDoc(ref, userProfile('user-1', { extraField: 'nope' })),
    );

    const { name: _removed, ...missingName } = userProfile('user-1');
    await assertFails(setDoc(ref, missingName));
  });

  test('user cannot change role, email, id, or add extra fields on update', async () => {
    await seedDocument('users/user-1', userProfile('user-1'));
    const db = authedDb('user-1');
    const ref = doc(db, 'users/user-1');

    await assertFails(updateDoc(ref, { role: 'tutor' }));
    await assertFails(updateDoc(ref, { email: 'new@example.com' }));
    await assertFails(updateDoc(ref, { id: 'different-id' }));
    await assertFails(updateDoc(ref, { extraField: true }));
  });
});

describe('tutorProfiles/{userId}', () => {
  test('tutor profiles can be read and listed publicly', async () => {
    await seedDocument('tutorProfiles/tutor-1', tutorProfile('tutor-1'));
    const db = unauthedDb();

    await assertSucceeds(getDoc(doc(db, 'tutorProfiles/tutor-1')));
    await assertSucceeds(getDocs(collection(db, 'tutorProfiles')));
  });

  test('authenticated tutor can create their own profile with zero ratings', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    const db = authedDb('tutor-1');

    await assertSucceeds(
      setDoc(
        doc(db, 'tutorProfiles/tutor-1'),
        tutorProfile('tutor-1', {
          educationStatus: 'learning',
          photoUrl: 'https://example.com/tutor.png',
        }),
      ),
    );
  });

  test('tutor can update their own profile fields while ratings remain unchanged', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    await seedDocument(
      'tutorProfiles/tutor-1',
      tutorProfile('tutor-1', { ratingAverage: 4.5, ratingCount: 2 }),
    );
    const db = authedDb('tutor-1');

    await assertSucceeds(
      updateDoc(doc(db, 'tutorProfiles/tutor-1'), {
        bio: 'Updated bio',
        pricePerHour: 300,
        subjectIds: ['mathematics', 'physics'],
        availability: ['Tuesday'],
        photoUrl: 'https://example.com/avatar.jpg',
      }),
    );
  });

  test('signed-in non-owner can adjust ratingAverage and ratingCount by +1 or -1', async () => {
    await seedDocument(
      'tutorProfiles/tutor-1',
      tutorProfile('tutor-1', { ratingAverage: 4, ratingCount: 1 }),
    );
    const db = authedDb('student-1');
    const ref = doc(db, 'tutorProfiles/tutor-1');

    await assertSucceeds(
      updateDoc(ref, { ratingAverage: 4.5, ratingCount: 2 }),
    );
    await assertSucceeds(
      updateDoc(ref, { ratingAverage: 4, ratingCount: 1 }),
    );
    await assertSucceeds(
      updateDoc(ref, { ratingAverage: 0, ratingCount: 0 }),
    );
  });

  test('unauthenticated user cannot create, update, or delete tutor profiles', async () => {
    await seedDocument('tutorProfiles/tutor-1', tutorProfile('tutor-1'));
    const db = unauthedDb();

    await assertFails(
      setDoc(doc(db, 'tutorProfiles/tutor-2'), tutorProfile('tutor-2')),
    );
    await assertFails(
      updateDoc(doc(db, 'tutorProfiles/tutor-1'), {
        ratingAverage: 5,
        ratingCount: 1,
      }),
    );
    await assertFails(deleteDoc(doc(db, 'tutorProfiles/tutor-1')));
  });

  test('student or user without profile doc cannot create a tutor profile', async () => {
    await seedDocument('users/student-1', userProfile('student-1'));
    await assertFails(
      setDoc(
        doc(authedDb('student-1'), 'tutorProfiles/student-1'),
        tutorProfile('student-1'),
      ),
    );

    await assertFails(
      setDoc(
        doc(authedDb('ghost-1'), 'tutorProfiles/ghost-1'),
        tutorProfile('ghost-1'),
      ),
    );
  });

  test('user cannot create a tutor profile for another user', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    const db = authedDb('tutor-1');

    await assertFails(
      setDoc(
        doc(db, 'tutorProfiles/other-tutor'),
        tutorProfile('other-tutor'),
      ),
    );
  });

  test('tutor cannot create profile with nonzero ratings or invalid fields', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    const db = authedDb('tutor-1');
    const ref = doc(db, 'tutorProfiles/tutor-1');

    await assertFails(
      setDoc(ref, tutorProfile('tutor-1', { ratingAverage: 5, ratingCount: 1 })),
    );
    await assertFails(
      setDoc(ref, tutorProfile('tutor-1', { userId: 'other-user' })),
    );
    await assertFails(
      setDoc(ref, tutorProfile('tutor-1', { pricePerHour: -10 })),
    );
    await assertFails(
      setDoc(ref, tutorProfile('tutor-1', { educationStatus: 'phd' })),
    );
    await assertFails(setDoc(ref, tutorProfile('tutor-1', { photoUrl: 42 })));
    await assertFails(setDoc(ref, tutorProfile('tutor-1', { extra: true })));

    const { bio: _removed, ...missingBio } = tutorProfile('tutor-1');
    await assertFails(setDoc(ref, missingBio));
  });

  test('tutor cannot change own ratings or save invalid field values on update', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    await seedDocument(
      'tutorProfiles/tutor-1',
      tutorProfile('tutor-1', { ratingAverage: 4.5, ratingCount: 10 }),
    );
    const db = authedDb('tutor-1');
    const ref = doc(db, 'tutorProfiles/tutor-1');

    await assertFails(
      updateDoc(ref, { ratingAverage: 5, ratingCount: 11 }),
    );
    await assertFails(updateDoc(ref, { pricePerHour: -1 }));
    await assertFails(updateDoc(ref, { educationStatus: 'invalid' }));
    await assertFails(updateDoc(ref, { extraField: 'nope' }));
  });

  test('student cannot update non-rating fields on a tutor profile', async () => {
    await seedDocument('users/student-1', userProfile('student-1'));
    await seedDocument('tutorProfiles/student-1', tutorProfile('student-1'));
    await seedDocument('tutorProfiles/tutor-1', tutorProfile('tutor-1'));

    const db = authedDb('student-1');

    await assertFails(
      updateDoc(doc(db, 'tutorProfiles/student-1'), {
        bio: 'Updated by a student',
      }),
    );
    await assertFails(
      updateDoc(doc(db, 'tutorProfiles/tutor-1'), {
        bio: 'Tampered bio',
        ratingAverage: 5,
        ratingCount: 1,
      }),
    );
  });

  test('signed-in non-owner cannot perform invalid rating updates', async () => {
    await seedDocument(
      'tutorProfiles/tutor-1',
      tutorProfile('tutor-1', { ratingAverage: 0, ratingCount: 0 }),
    );
    const db = authedDb('student-1');
    const ref = doc(db, 'tutorProfiles/tutor-1');

    // Cannot jump by +2
    await assertFails(
      updateDoc(ref, { ratingAverage: 4, ratingCount: 2 }),
    );
    // Cannot keep count unchanged
    await assertFails(
      updateDoc(ref, { ratingAverage: 5, ratingCount: 0 }),
    );
    // Cannot decrement below 0
    await assertFails(
      updateDoc(ref, { ratingAverage: 0, ratingCount: -1 }),
    );
    // Cannot exceed ratingAverage bounds
    await assertFails(
      updateDoc(ref, { ratingAverage: 5.5, ratingCount: 1 }),
    );
    await assertFails(
      updateDoc(ref, { ratingAverage: -0.5, ratingCount: 1 }),
    );
  });

  test('nobody can delete a tutor profile', async () => {
    await seedDocument(
      'users/tutor-1',
      userProfile('tutor-1', { role: 'tutor' }),
    );
    await seedDocument('tutorProfiles/tutor-1', tutorProfile('tutor-1'));

    await assertFails(deleteDoc(doc(authedDb('tutor-1'), 'tutorProfiles/tutor-1')));
    await assertFails(deleteDoc(doc(authedDb('student-1'), 'tutorProfiles/tutor-1')));
  });
});

describe('bookings/{bookingId}', () => {
  test('signed-in student can create a pending booking for themselves', async () => {
    const db = authedDb('student-1');

    await assertSucceeds(
      setDoc(doc(db, 'bookings/b-1'), bookingData('b-1')),
    );
  });

  test('requester and assigned tutor can read and query their own bookings', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));

    const studentDb = authedDb('student-1');
    await assertSucceeds(getDoc(doc(studentDb, 'bookings/b-1')));
    await assertSucceeds(
      getDocs(
        query(
          collection(studentDb, 'bookings'),
          where('requestedById', '==', 'student-1'),
        ),
      ),
    );

    const tutorDb = authedDb('tutor-1');
    await assertSucceeds(getDoc(doc(tutorDb, 'bookings/b-1')));
    await assertSucceeds(
      getDocs(
        query(
          collection(tutorDb, 'bookings'),
          where('tutorId', '==', 'tutor-1'),
        ),
      ),
    );
  });

  test('requester and assigned tutor can update only the status field', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));

    const tutorDb = authedDb('tutor-1');
    const tutorRef = doc(tutorDb, 'bookings/b-1');
    await assertSucceeds(updateDoc(tutorRef, { status: 'accepted' }));
    await assertSucceeds(updateDoc(tutorRef, { status: 'declined' }));
    await assertSucceeds(updateDoc(tutorRef, { status: 'completed' }));

    const studentDb = authedDb('student-1');
    await assertSucceeds(
      updateDoc(doc(studentDb, 'bookings/b-1'), { status: 'cancelled' }),
    );
  });

  test('unauthenticated user cannot read, create, update, or delete bookings', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));
    const db = unauthedDb();

    await assertFails(getDoc(doc(db, 'bookings/b-1')));
    await assertFails(setDoc(doc(db, 'bookings/b-2'), bookingData('b-2')));
    await assertFails(updateDoc(doc(db, 'bookings/b-1'), { status: 'accepted' }));
    await assertFails(deleteDoc(doc(db, 'bookings/b-1')));
  });

  test('unrelated signed-in user cannot read, query, update, or delete a booking', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));
    const db = authedDb('outsider-1');

    await assertFails(getDoc(doc(db, 'bookings/b-1')));
    await assertFails(getDocs(collection(db, 'bookings')));
    await assertFails(updateDoc(doc(db, 'bookings/b-1'), { status: 'accepted' }));
    await assertFails(deleteDoc(doc(db, 'bookings/b-1')));
  });

  test('user cannot create booking for another user, with non-pending status, or invalid fields', async () => {
    const db = authedDb('student-1');

    await assertFails(
      setDoc(
        doc(db, 'bookings/b-other'),
        bookingData('b-other', { requestedById: 'student-2' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-accepted'),
        bookingData('b-accepted', { status: 'accepted' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-mismatch'),
        bookingData('wrong-id'),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-zero'),
        bookingData('b-zero', { durationMinutes: 0 }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-float'),
        bookingData('b-float', { durationMinutes: 45.5 }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-str-start'),
        bookingData('b-str-start', { start: '2026-12-30T10:00:00Z' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-str-created'),
        bookingData('b-str-created', { createdAt: '2026-12-29T08:00:00Z' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'bookings/b-extra'),
        bookingData('b-extra', { notes: 'unexpected' }),
      ),
    );

    const { subjectId: _removed, ...missingSubject } = bookingData('b-missing');
    await assertFails(setDoc(doc(db, 'bookings/b-missing'), missingSubject));
  });

  test('participants cannot modify non-status fields or set an invalid status', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));
    const studentRef = doc(authedDb('student-1'), 'bookings/b-1');
    const tutorRef = doc(authedDb('tutor-1'), 'bookings/b-1');

    await assertFails(updateDoc(studentRef, { durationMinutes: 90 }));
    await assertFails(updateDoc(studentRef, { tutorId: 'tutor-2' }));
    await assertFails(updateDoc(studentRef, { studentName: 'Changed' }));
    await assertFails(updateDoc(tutorRef, { status: 'approved' }));
    await assertFails(
      updateDoc(tutorRef, { status: 'accepted', subjectId: 'physics' }),
    );
    await assertFails(
      updateDoc(tutorRef, { status: 'accepted', extraField: true }),
    );
  });

  test('participants cannot delete bookings', async () => {
    await seedDocument('bookings/b-1', bookingData('b-1'));

    await assertFails(deleteDoc(doc(authedDb('student-1'), 'bookings/b-1')));
    await assertFails(deleteDoc(doc(authedDb('tutor-1'), 'bookings/b-1')));
  });
});

describe('reviews/{bookingId}', () => {
  test('reviews can be read and queried publicly', async () => {
    await seedDocument('reviews/b-1', reviewData('b-1'));
    const db = unauthedDb();

    await assertSucceeds(getDoc(doc(db, 'reviews/b-1')));
    await assertSucceeds(
      getDocs(
        query(collection(db, 'reviews'), where('tutorId', '==', 'tutor-1')),
      ),
    );
  });

  test('requester can create a review for a completed booking (ratings 1 and 5)', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );
    await seedDocument(
      'bookings/b-2',
      bookingData('b-2', { status: 'completed' }),
    );
    const db = authedDb('student-1');

    await assertSucceeds(
      setDoc(doc(db, 'reviews/b-1'), reviewData('b-1', { rating: 1 })),
    );
    await assertSucceeds(
      setDoc(doc(db, 'reviews/b-2'), reviewData('b-2', { rating: 5 })),
    );
  });

  test('requester can delete their own review', async () => {
    await seedDocument('reviews/b-1', reviewData('b-1'));
    const db = authedDb('student-1');

    await assertSucceeds(deleteDoc(doc(db, 'reviews/b-1')));
  });

  test('requester can atomically add and delete a review with tutor rating updates', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );
    await seedDocument(
      'tutorProfiles/tutor-1',
      tutorProfile('tutor-1', { ratingAverage: 0, ratingCount: 0 }),
    );

    const db = authedDb('student-1');
    const reviewRef = doc(db, 'reviews/b-1');
    const tutorRef = doc(db, 'tutorProfiles/tutor-1');

    await assertSucceeds(
      runTransaction(db, async (tx) => {
        const existing = await tx.get(reviewRef);
        const tutorSnap = await tx.get(tutorRef);
        if (existing.exists()) {
          throw new Error('Review should not exist yet');
        }
        const count = tutorSnap.data().ratingCount;
        const avg = tutorSnap.data().ratingAverage;
        const newCount = count + 1;
        const newAvg = (avg * count + 4) / newCount;

        tx.set(reviewRef, reviewData('b-1', { rating: 4 }));
        tx.update(tutorRef, {
          ratingAverage: newAvg,
          ratingCount: newCount,
        });
      }),
    );

    await assertSucceeds(
      runTransaction(db, async (tx) => {
        const reviewSnap = await tx.get(reviewRef);
        const tutorSnap = await tx.get(tutorRef);
        const rating = reviewSnap.data().rating;
        const count = tutorSnap.data().ratingCount;
        const avg = tutorSnap.data().ratingAverage;
        const newCount = count - 1;
        const newAvg = newCount === 0 ? 0 : (avg * count - rating) / newCount;

        tx.delete(reviewRef);
        tx.update(tutorRef, {
          ratingAverage: newAvg,
          ratingCount: newCount,
        });
      }),
    );
  });

  test('unauthenticated user cannot create, update, or delete reviews', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );
    await seedDocument('reviews/b-2', reviewData('b-2'));
    const db = unauthedDb();

    await assertFails(setDoc(doc(db, 'reviews/b-1'), reviewData('b-1')));
    await assertFails(updateDoc(doc(db, 'reviews/b-2'), { comment: 'Edit' }));
    await assertFails(deleteDoc(doc(db, 'reviews/b-2')));
  });

  test('cannot create review without a completed booking', async () => {
    const db = authedDb('student-1');

    // Booking does not exist
    await assertFails(setDoc(doc(db, 'reviews/missing'), reviewData('missing')));

    for (const status of ['pending', 'accepted', 'declined', 'cancelled']) {
      const id = `b-${status}`;
      await seedDocument(`bookings/${id}`, bookingData(id, { status }));
      await assertFails(setDoc(doc(db, `reviews/${id}`), reviewData(id)));
    }
  });

  test('tutor or unrelated user cannot create a review for someone else booking', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );

    await assertFails(
      setDoc(
        doc(authedDb('tutor-1'), 'reviews/b-1'),
        reviewData('b-1', { reviewerId: 'tutor-1' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(authedDb('outsider-1'), 'reviews/b-1'),
        reviewData('b-1', { reviewerId: 'outsider-1' }),
      ),
    );
  });

  test('requester cannot create review with mismatched ids or invalid fields', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );
    const db = authedDb('student-1');
    const ref = doc(db, 'reviews/b-1');

    await assertFails(setDoc(ref, reviewData('b-1', { reviewerId: 'student-2' })));
    await assertFails(setDoc(ref, reviewData('b-1', { tutorId: 'tutor-2' })));
    await assertFails(setDoc(ref, reviewData('wrong-booking')));
    await assertFails(setDoc(ref, reviewData('b-1', { rating: 0 })));
    await assertFails(setDoc(ref, reviewData('b-1', { rating: 6 })));
    await assertFails(setDoc(ref, reviewData('b-1', { rating: 4.5 })));
    await assertFails(
      setDoc(ref, reviewData('b-1', { createdAt: '2026-12-30T12:00:00Z' })),
    );
    await assertFails(setDoc(ref, reviewData('b-1', { extra: true })));

    const { comment: _removed, ...missingComment } = reviewData('b-1');
    await assertFails(setDoc(ref, missingComment));
  });

  test('duplicate review and updates to existing reviews are denied', async () => {
    await seedDocument(
      'bookings/b-1',
      bookingData('b-1', { status: 'completed' }),
    );
    await seedDocument('reviews/b-1', reviewData('b-1'));

    const studentDb = authedDb('student-1');
    await assertFails(
      setDoc(doc(studentDb, 'reviews/b-1'), reviewData('b-1', { rating: 3 })),
    );
    await assertFails(
      updateDoc(doc(studentDb, 'reviews/b-1'), { comment: 'Edited' }),
    );
    await assertFails(
      updateDoc(doc(authedDb('tutor-1'), 'reviews/b-1'), { comment: 'Edited' }),
    );
  });

  test('tutor or unrelated user cannot delete someone else review', async () => {
    await seedDocument('reviews/b-1', reviewData('b-1'));

    await assertFails(deleteDoc(doc(authedDb('tutor-1'), 'reviews/b-1')));
    await assertFails(deleteDoc(doc(authedDb('outsider-1'), 'reviews/b-1')));
  });
});
