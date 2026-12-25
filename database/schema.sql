PRAGMA foreign_keys = ON;
CREATE TABLE profiles (
  id TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL CHECK (kind IN ('self','child','person')),
  display_name TEXT NOT NULL, avatar TEXT, time_zone TEXT NOT NULL,
  remote_uid TEXT, created_at INTEGER NOT NULL);
CREATE TABLE spaces (
  id TEXT NOT NULL PRIMARY KEY, type TEXT NOT NULL CHECK (type IN ('personal','shared','managed')),
  doer_profile_id TEXT REFERENCES profiles(id), owner_uid TEXT,
  my_role TEXT NOT NULL CHECK (my_role IN ('doer','helper','parent')),
  title TEXT NOT NULL, pair_id TEXT, parent_confirms INTEGER NOT NULL DEFAULT 0,
  synced_at INTEGER, ended_at INTEGER,
  -- Sharing rests. The last two are choices of this phone only.
  paused INTEGER NOT NULL DEFAULT 0, tell_updates INTEGER NOT NULL DEFAULT 0, summary_at INTEGER);
CREATE TABLE space_members (
  space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  uid TEXT NOT NULL, role TEXT NOT NULL, name TEXT NOT NULL, cheer TEXT, since INTEGER,
  PRIMARY KEY (space_id, uid));
-- Invites this phone made. They are in the cloud too.
CREATE TABLE invites (
  code TEXT NOT NULL PRIMARY KEY, space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  role TEXT NOT NULL, note TEXT, pair_code TEXT, expires_at INTEGER NOT NULL);
CREATE TABLE routines (
  id TEXT NOT NULL PRIMARY KEY, space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  title TEXT NOT NULL, icon TEXT NOT NULL, pack TEXT, prayer TEXT,
  kind TEXT NOT NULL CHECK (kind IN ('tick','count','timer','clock','steps','rating')), unit TEXT,
  status TEXT NOT NULL CHECK (status IN ('proposed','active','archived')),
  sort_order INTEGER NOT NULL DEFAULT 0, created_by TEXT,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
  -- A name from design/tokens.json. The zone is null when it follows the doer.
  colour TEXT NOT NULL DEFAULT 'indigo', time_zone TEXT,
  -- Who changed it last, why it was suggested, and since when others see it.
  changed_by TEXT, why TEXT CHECK (length(why) <= 140), shared_from TEXT);
CREATE TABLE routine_versions (
  routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  from_day TEXT NOT NULL, repeat TEXT NOT NULL, target REAL NOT NULL DEFAULT 1,
  slots TEXT NOT NULL, steps TEXT, quick_add TEXT,
  until_day TEXT, PRIMARY KEY (routine_id, from_day));
CREATE TABLE events (
  id TEXT NOT NULL PRIMARY KEY, space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  day TEXT NOT NULL, slot INTEGER NOT NULL DEFAULT 0,
  action TEXT NOT NULL CHECK (action IN ('done','skip','excuse','void','confirm')),
  amount REAL NOT NULL DEFAULT 1, detail TEXT, target_event TEXT,
  done_at INTEGER NOT NULL, logged_at INTEGER NOT NULL, zone TEXT NOT NULL,
  source TEXT NOT NULL CHECK (source IN ('app','reminder','widget','later')),
  actor_uid TEXT);
CREATE INDEX events_by_routine ON events (routine_id, day);
CREATE INDEX events_by_space ON events (space_id, day);
CREATE TABLE pauses (
  id TEXT NOT NULL PRIMARY KEY, space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  from_day TEXT NOT NULL, to_day TEXT, reason TEXT,
  -- Everything in the space, unless one of these narrows it.
  routine_id TEXT REFERENCES routines(id) ON DELETE CASCADE,
  only_prayers INTEGER NOT NULL DEFAULT 0);
CREATE TABLE goals (
  id TEXT NOT NULL PRIMARY KEY, routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  amount REAL NOT NULL, from_day TEXT NOT NULL, to_day TEXT NOT NULL);
CREATE TABLE makeup_opening (prayer TEXT NOT NULL PRIMARY KEY, count INTEGER NOT NULL, as_of TEXT NOT NULL);
CREATE TABLE day_results (
  routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  day TEXT NOT NULL, status TEXT NOT NULL, amount REAL NOT NULL, target REAL NOT NULL,
  PRIMARY KEY (routine_id, day)) WITHOUT ROWID;
CREATE TABLE reminders (
  routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  slot INTEGER NOT NULL, offset_min INTEGER NOT NULL DEFAULT 0,
  enabled INTEGER NOT NULL DEFAULT 1, important INTEGER NOT NULL DEFAULT 0,
  -- Minutes between reminders that go on until the evening. Null is once.
  every_min INTEGER,
  PRIMARY KEY (routine_id, slot));
CREATE TABLE alarms (notification_id INTEGER PRIMARY KEY, routine_id TEXT NOT NULL,
  day TEXT NOT NULL, slot INTEGER NOT NULL, fire_at INTEGER NOT NULL);
-- Daily updates. One card per space per day; at most one reply per person. Not a chat.
CREATE TABLE daily_updates (
  space_id TEXT NOT NULL REFERENCES spaces(id) ON DELETE CASCADE,
  day TEXT NOT NULL, state TEXT NOT NULL CHECK (state IN ('draft','queued','sent')),
  auto INTEGER NOT NULL DEFAULT 0, mood INTEGER CHECK (mood BETWEEN 1 AND 5),
  note TEXT CHECK (length(note) <= 140), done INTEGER NOT NULL, total INTEGER NOT NULL,
  items TEXT NOT NULL, sent_at INTEGER, updated_at INTEGER NOT NULL,
  PRIMARY KEY (space_id, day));
CREATE TABLE update_replies (
  space_id TEXT NOT NULL, day TEXT NOT NULL, uid TEXT NOT NULL,
  emoji TEXT, text TEXT CHECK (length(text) <= 140), seen_at INTEGER, replied_at INTEGER,
  PRIMARY KEY (space_id, day, uid),
  FOREIGN KEY (space_id, day) REFERENCES daily_updates(space_id, day) ON DELETE CASCADE);
-- The person's own mood, note and reasons for a day. Private until put on an update.
CREATE TABLE day_notes (
  day TEXT NOT NULL PRIMARY KEY, mood INTEGER CHECK (mood BETWEEN 1 AND 5),
  note TEXT CHECK (length(note) <= 140), reasons TEXT NOT NULL DEFAULT '{}', closed_at INTEGER);
CREATE TABLE milestones (key TEXT NOT NULL PRIMARY KEY, reached_on TEXT NOT NULL, seen INTEGER NOT NULL DEFAULT 0);
-- The Notifications screen. Built on the phone from what sync brings in.
CREATE TABLE inbox (
  id TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL, space_id TEXT, ref TEXT,
  at INTEGER NOT NULL, read_at INTEGER);
CREATE TABLE blocked (uid TEXT NOT NULL PRIMARY KEY, name TEXT, at INTEGER NOT NULL);
CREATE TABLE outbox (
  seq INTEGER PRIMARY KEY AUTOINCREMENT, path TEXT NOT NULL, payload TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0, next_try_at INTEGER NOT NULL DEFAULT 0, last_error TEXT);
CREATE TABLE kv (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
