// What `deleteAll` in lib/data/remote/sync.dart does, for someone without the
// app. `cloud` is made in delete.js, and by the test.

export async function eraseAll(cloud, uid) {
  const invites = await cloud.invitesOf(uid);
  if (invites.length) await cloud.remove(invites);
  const own = `spaces/p_${uid}`;
  for (const space of await cloud.spacesOf(uid)) {
    if (space.path === own) continue;
    const { members = {}, memberIds = [], ownerUid } = space.data;
    const isAlone = memberIds.length === 1 && ownerUid === uid;
    if (members[uid] === 'doer' || isAlone) {
      await eraseSpace(cloud, space.path);
    } else {
      // The history belongs to the person who was helped.
      await cloud.leave(space.path, uid);
    }
  }
  await cloud.remove([`users/${uid}`]);
  if (await cloud.exists(own)) await eraseSpace(cloud, own);
}

async function eraseSpace(cloud, path) {
  // Parts first: without the space nobody could reach them any more.
  for (const part of ['days', 'routines', 'updates']) {
    const paths = await cloud.list(`${path}/${part}`);
    for (let i = 0; i < paths.length; i += 100) {
      await cloud.remove(paths.slice(i, i + 100));
    }
  }
  await cloud.remove([path]);
}
