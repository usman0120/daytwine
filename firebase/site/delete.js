import { eraseAll } from '/erase.js';
import { say } from '/words.js';

// An address, not a password. The rules decide what anyone may do.
firebase.initializeApp({
  apiKey: 'AIzaSyCjgLKZOOC4sMGJwMj6zqbHYaoIKpOcIWU',
  appId: '1:500792675926:web:f71a7950b7931b320635f7',
  authDomain: location.hostname === 'localhost' ? 'daytwine-app.firebaseapp.com' : location.host,
  projectId: 'daytwine-app',
});
const auth = firebase.auth();
const store = firebase.firestore();
const values = firebase.firestore.FieldValue;
// Nothing stays in this browser.
auth.setPersistence(firebase.auth.Auth.Persistence.NONE);

const cloud = {
  spacesOf: async (uid) =>
    (await store.collection('spaces').where('memberIds', 'array-contains', uid).get())
      .docs.map((doc) => ({ path: doc.ref.path, data: doc.data() })),
  invitesOf: async (uid) =>
    (await store.collection('invites').where('createdBy', '==', uid).get())
      .docs.map((doc) => doc.ref.path),
  exists: async (path) => (await store.doc(path).get()).exists,
  list: async (path) => (await store.collection(path).get()).docs.map((doc) => doc.ref.path),
  remove: async (paths) => {
    const batch = store.batch();
    for (const path of paths) batch.delete(store.doc(path));
    await batch.commit();
  },
  leave: (path, uid) =>
    store.doc(path).update({
      [`members.${uid}`]: values.delete(),
      [`names.${uid}`]: values.delete(),
      memberIds: values.arrayRemove(uid),
      updatedAt: values.serverTimestamp(),
    }),
};

const $ = (id) => document.getElementById(id);
const buttons = document.querySelectorAll('button');

function show(step) {
  for (const part of document.querySelectorAll('[data-step]')) {
    part.hidden = part.dataset.step !== step;
  }
}

async function run(work) {
  $('note').textContent = '';
  for (const button of buttons) button.disabled = true;
  try {
    await work();
  } catch (error) {
    const isWrong = /wrong-password|user-not-found|invalid-(credential|email|login)/i
      .test(error.code ?? '');
    $('note').textContent = isWrong
      ? say('delete.wrong', 'The email or password is not right.')
      : say('delete.fail', 'It could not finish. Check the internet and try again.');
  } finally {
    for (const button of buttons) button.disabled = false;
  }
}

function signedIn() {
  $('who').textContent = auth.currentUser.email;
  show('sure');
}

$('sign').addEventListener('submit', (event) => {
  event.preventDefault();
  run(async () => {
    await auth.signInWithEmailAndPassword($('email').value.trim(), $('password').value);
    $('password').value = '';
    signedIn();
  });
});
$('google').addEventListener('click', () => run(async () => {
  await auth.signInWithPopup(new firebase.auth.GoogleAuthProvider());
  signedIn();
}));
$('forgot').addEventListener('click', () => run(async () => {
  if (!$('email').reportValidity()) return;
  // The same answer for everyone, so that nobody learns who has an account.
  await auth.sendPasswordResetEmail($('email').value.trim()).catch((error) => {
    if (error.code !== 'auth/user-not-found') throw error;
  });
  $('note').textContent = say('delete.sent', 'If this email has an account, a link was sent.');
}));
$('no').addEventListener('click', () => run(async () => {
  await auth.signOut();
  show('sign');
}));
$('yes').addEventListener('click', () => run(async () => {
  $('note').textContent = say('delete.busy', 'Deleting. Keep this page open.');
  await eraseAll(cloud, auth.currentUser.uid);
  await auth.currentUser.delete();
  show('done');
  $('note').textContent = '';
}));
