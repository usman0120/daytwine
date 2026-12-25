// The web page deletes the same as the app. Run: npm run site
import assert from 'node:assert/strict';
import test from 'node:test';
import { eraseAll } from './site/erase.js';

function cloudWith(docs) {
  const log = [];
  return {
    docs,
    log,
    spacesOf: async (uid) =>
      Object.entries(docs)
        .filter(([path, data]) => /^spaces\/[^/]+$/.test(path) && data.memberIds.includes(uid))
        .map(([path, data]) => ({ path, data })),
    invitesOf: async (uid) =>
      Object.keys(docs).filter((p) => p.startsWith('invites/') && docs[p].createdBy === uid),
    exists: async (path) => path in docs,
    list: async (path) => Object.keys(docs).filter((p) => p.startsWith(`${path}/`)),
    remove: async (paths) => {
      assert.ok(paths.length <= 100);
      for (const path of paths) {
        const space = path.split('/').slice(0, 2).join('/');
        if (path !== space && path.startsWith('spaces/')) assert.ok(space in docs, 'too late');
        log.push(path);
        delete docs[path];
      }
    },
    leave: async (path, uid) => {
      delete docs[path].members[uid];
      docs[path].memberIds = docs[path].memberIds.filter((id) => id !== uid);
    },
  };
}
const space = (members, ownerUid) => ({ members, ownerUid, memberIds: Object.keys(members) });

test('it deletes what is theirs and leaves the people they helped', async () => {
  const docs = {
    'users/me': {},
    'users/amma': {},
    'invites/A': { createdBy: 'me' },
    'invites/B': { createdBy: 'amma' },
    'spaces/p_me': space({ me: 'doer' }, 'me'),
    'spaces/p_me/routines/a': {},
    'spaces/mine': space({ me: 'doer', amma: 'helper' }, 'amma'),
    'spaces/mine/updates/2027-01-26': {},
    'spaces/hers': space({ amma: 'doer', me: 'helper' }, 'me'),
    'spaces/hers/days/2027-01-26': {},
    'spaces/waiting': space({ me: 'helper' }, 'me'),
    'spaces/waiting/routines/b': {},
    'spaces/child': space({ me: 'parent', dad: 'parent' }, 'me'),
  };
  for (let i = 0; i < 250; i++) docs[`spaces/p_me/days/${i}`] = {};
  const cloud = cloudWith(docs);
  await eraseAll(cloud, 'me');
  assert.deepEqual(Object.keys(docs).sort(), [
    'invites/B',
    'spaces/child',
    'spaces/hers',
    'spaces/hers/days/2027-01-26',
    'users/amma',
  ]);
  assert.deepEqual(docs['spaces/hers'].memberIds, ['amma']);
  // The own space goes last, so that a second try still finds everything.
  assert.equal(cloud.log.at(-1), 'spaces/p_me');
});

test('an account that never saved anything can go too', async () => {
  const cloud = cloudWith({});
  await eraseAll(cloud, 'me');
  assert.deepEqual(cloud.log, ['users/me']);
});
