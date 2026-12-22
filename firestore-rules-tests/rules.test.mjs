import { readFileSync } from 'node:fs';
import { before, after, test } from 'node:test';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc,
  getDoc,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const PROJECT_ID = 'demo-tutor-finder';

let testEnv;

before(async () => {
  const rules = readFileSync(
    new URL('../firestore.rules', import.meta.url),
    'utf8',
  );

  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules,
    },
  });
});

after(async () => {
  if (testEnv) {
    await testEnv.cleanup();
  }
});

function userProfile(id, email = `${id}@example.com`) {
  return {
    id,
    name: 'Test User',
    email,
    role: 'student',
    photoUrl: null,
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

async function seedDocument(path, data) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), data);
  });
}

test('authenticated user can create and read their own user document', async () => {
  const db = testEnv.authenticatedContext('user-1', {
    email: 'user-1@example.com',
  }).firestore();

  const reference = doc(db, 'users/user-1');

  await assertSucceeds(setDoc(reference, userProfile('user-1')));
  await assertSucceeds(getDoc(reference));
});

test('user cannot read another user document', async () => {
  await seedDocument('users/user-2', userProfile('user-2'));

  const db = testEnv.authenticatedContext('user-1', {
    email: 'user-1@example.com',
  }).firestore();

  await assertFails(getDoc(doc(db, 'users/user-2')));
});

test('user can update permitted fields in their own document', async () => {
  await seedDocument('users/user-3', userProfile('user-3'));

  const db = testEnv.authenticatedContext('user-3', {
    email: 'user-3@example.com',
  }).firestore();

  await assertSucceeds(
    updateDoc(doc(db, 'users/user-3'), {
      name: 'Updated Name',
    }),
  );
});

test('user cannot change their role', async () => {
  await seedDocument('users/user-4', userProfile('user-4'));

  const db = testEnv.authenticatedContext('user-4', {
    email: 'user-4@example.com',
  }).firestore();

  await assertFails(
    updateDoc(doc(db, 'users/user-4'), {
      role: 'tutor',
    }),
  );
});

test('tutor profiles can be read publicly', async () => {
  await seedDocument(
    'tutorProfiles/tutor-1',
    tutorProfile('tutor-1'),
  );

  const db = testEnv.unauthenticatedContext().firestore();

  await assertSucceeds(
    getDoc(doc(db, 'tutorProfiles/tutor-1')),
  );
});

test('authenticated tutor can create their own profile with zero ratings', async () => {
  await seedDocument('users/tutor-2', {
    ...userProfile('tutor-2'),
    role: 'tutor',
  });

  const db = testEnv.authenticatedContext('tutor-2', {
    email: 'tutor-2@example.com',
  }).firestore();

  await assertSucceeds(
    setDoc(
      doc(db, 'tutorProfiles/tutor-2'),
      tutorProfile('tutor-2'),
    ),
  );
});

test('student cannot create their own tutor profile', async () => {
  await seedDocument('users/student-6', userProfile('student-6'));

  const db = testEnv.authenticatedContext('student-6', {
    email: 'student-6@example.com',
  }).firestore();

  await assertFails(
    setDoc(
      doc(db, 'tutorProfiles/student-6'),
      tutorProfile('student-6'),
    ),
  );
});

test('user cannot create a tutor profile for another user', async () => {
  const db = testEnv.authenticatedContext('user-5', {
    email: 'user-5@example.com',
  }).firestore();

  await assertFails(
    setDoc(
      doc(db, 'tutorProfiles/another-user'),
      tutorProfile('another-user'),
    ),
  );
});

test('tutor cannot change their own rating fields', async () => {
  await seedDocument('users/tutor-3', {
    ...userProfile('tutor-3'),
    role: 'tutor',
  });

  await seedDocument(
    'tutorProfiles/tutor-3',
    tutorProfile('tutor-3', {
      ratingAverage: 4.5,
      ratingCount: 10,
    }),
  );

  const db = testEnv.authenticatedContext('tutor-3', {
    email: 'tutor-3@example.com',
  }).firestore();

  await assertFails(
    updateDoc(doc(db, 'tutorProfiles/tutor-3'), {
      ratingAverage: 5,
      ratingCount: 11,
    }),
  );
});

test('student cannot update a tutor profile', async () => {
  await seedDocument('users/student-7', userProfile('student-7'));
  await seedDocument(
    'tutorProfiles/student-7',
    tutorProfile('student-7'),
  );

  const db = testEnv.authenticatedContext('student-7', {
    email: 'student-7@example.com',
  }).firestore();

  await assertFails(
    updateDoc(doc(db, 'tutorProfiles/student-7'), {
      bio: 'Updated by a student',
    }),
  );
});

test('unauthenticated user cannot create a user document', async () => {
  const db = testEnv.unauthenticatedContext().firestore();

  await assertFails(
    setDoc(
      doc(db, 'users/anonymous-user'),
      userProfile('anonymous-user'),
    ),
  );
});

test('tutor cannot create a profile with a nonzero initial rating', async () => {
  await seedDocument('users/tutor-4', {
    ...userProfile('tutor-4'),
    role: 'tutor',
  });

  const db = testEnv.authenticatedContext('tutor-4', {
    email: 'tutor-4@example.com',
  }).firestore();

  await assertFails(
    setDoc(
      doc(db, 'tutorProfiles/tutor-4'),
      tutorProfile('tutor-4', {
        ratingAverage: 5,
        ratingCount: 1,
      }),
    ),
  );
});
