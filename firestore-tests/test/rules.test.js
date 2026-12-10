// Firestore security rules tests: run with `npm test` (starts the emulator).
import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, Timestamp,
} from 'firebase/firestore';

let env;
const ALICE = 'alice';
const BOB = 'bob';

const profile = (email) => ({
  fullName: 'Alice Cruz',
  email,
  role: 'student',
  dailyBudget: 250,
  xp: 0,
});
const meal = { name: 'Egg fried rice', cost: 45, calories: 520, eatenAt: Timestamp.now() };

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-nutritrack',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const as = (uid) =>
  env.authenticatedContext(uid, { email: `${uid}@usjr.edu.ph` }).firestore();
const guest = () => env.unauthenticatedContext().firestore();

test('owner can create and read their own profile', async () => {
  const db = as(ALICE);
  await assertSucceeds(setDoc(doc(db, 'users', ALICE), profile('alice@usjr.edu.ph')));
  await assertSucceeds(getDoc(doc(db, 'users', ALICE)));
});

test('another user cannot read or change the profile', async () => {
  await assertSucceeds(setDoc(doc(as(ALICE), 'users', ALICE), profile('alice@usjr.edu.ph')));
  const bob = as(BOB);
  await assertFails(getDoc(doc(bob, 'users', ALICE)));
  await assertFails(updateDoc(doc(bob, 'users', ALICE), { dailyBudget: 1 }));
});

test('signed-out visitor cannot read anything', async () => {
  await assertFails(getDoc(doc(guest(), 'users', ALICE)));
  await assertFails(getDoc(doc(guest(), 'users', ALICE, 'meals', 'm1')));
});

test('owner cannot make themselves admin or fake another email', async () => {
  const db = as(ALICE);
  await assertFails(setDoc(doc(db, 'users', ALICE), { ...profile('alice@usjr.edu.ph'), role: 'admin' }));
  await assertFails(setDoc(doc(db, 'users', ALICE), profile('someone@else.com')));
  await assertSucceeds(setDoc(doc(db, 'users', ALICE), profile('alice@usjr.edu.ph')));
  await assertFails(updateDoc(doc(db, 'users', ALICE), { role: 'admin' }));
});

test('owner can create, read, update and delete their meals', async () => {
  const ref = doc(as(ALICE), 'users', ALICE, 'meals', 'm1');
  await assertSucceeds(setDoc(ref, meal));
  await assertSucceeds(getDoc(ref));
  await assertSucceeds(updateDoc(ref, { cost: 60 }));
  await assertSucceeds(deleteDoc(ref));
});

test('another user cannot read, write or delete those meals', async () => {
  await assertSucceeds(setDoc(doc(as(ALICE), 'users', ALICE, 'meals', 'm1'), meal));
  const ref = doc(as(BOB), 'users', ALICE, 'meals', 'm1');
  await assertFails(getDoc(ref));
  await assertFails(setDoc(doc(as(BOB), 'users', ALICE, 'meals', 'm2'), meal));
  await assertFails(deleteDoc(ref));
});

test('bad data is rejected even for the owner', async () => {
  const db = as(ALICE);
  await assertFails(setDoc(doc(db, 'users', ALICE, 'meals', 'm1'), { ...meal, cost: -10 }));
  await assertFails(setDoc(doc(db, 'users', ALICE, 'meals', 'm1'), { ...meal, name: '' }));
  await assertFails(setDoc(doc(db, 'users', ALICE, 'pantry', 'p1'),
    { name: 'Rice', quantity: 0, unit: 'kg', category: 'Grains' }));
  await assertFails(setDoc(doc(db, 'users', ALICE, 'plan', 'x'),
    { name: 'Lunch', weekday: 9, cost: 40 }));
});

test('a guest can save a profile and data without an email', async () => {
  const guestDb = env.authenticatedContext('guest1', {}).firestore();
  await assertSucceeds(setDoc(doc(guestDb, 'users', 'guest1'), { ...profile(''), fullName: 'Guest' }));
  await assertSucceeds(setDoc(doc(guestDb, 'users', 'guest1', 'meals', 'm1'), meal));
  await assertFails(setDoc(doc(guestDb, 'users', 'guest2'), { ...profile(''), fullName: 'Guest' }));
});

test('a guest cannot claim an email they did not sign up with', async () => {
  const guestDb = env.authenticatedContext('guest1', {}).firestore();
  await assertSucceeds(setDoc(doc(guestDb, 'users', 'guest1'), { ...profile(''), fullName: 'Guest' }));
  await assertFails(updateDoc(doc(guestDb, 'users', 'guest1'), { email: 'someone@usjr.edu.ph' }));
});

test('an upgraded guest keeps their data and sets their real email once', async () => {
  const guestDb = env.authenticatedContext('guest1', {}).firestore();
  await assertSucceeds(setDoc(doc(guestDb, 'users', 'guest1'), { ...profile(''), fullName: 'Guest' }));
  await assertSucceeds(setDoc(doc(guestDb, 'users', 'guest1', 'meals', 'm1'), meal));
  const upgraded = env.authenticatedContext('guest1', { email: 'ana@usjr.edu.ph' }).firestore();
  await assertSucceeds(updateDoc(doc(upgraded, 'users', 'guest1'), { fullName: 'Ana Cruz', email: 'ana@usjr.edu.ph' }));
  await assertSucceeds(getDoc(doc(upgraded, 'users', 'guest1', 'meals', 'm1')));
  await assertFails(updateDoc(doc(upgraded, 'users', 'guest1'), { email: 'other@usjr.edu.ph' }));
});

test('profiles cannot be deleted from the app', async () => {
  const db = as(ALICE);
  await assertSucceeds(setDoc(doc(db, 'users', ALICE), profile('alice@usjr.edu.ph')));
  await assertFails(deleteDoc(doc(db, 'users', ALICE)));
});

