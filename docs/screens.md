# Screens and sheets

The prototype decides how each screen looks and what it says. Open one alone with
`prototype/index.html?start=ID`. More options, joined with `&`:

| Option | Values |
| --- | --- |
| `lang` | `en`, `ur` |
| `theme` | `light`, `dark` |
| `view` (calendar, routine) | `Day`, `Week`, `Month`, `Year` |
| `sheet` | any sheet ID below, with `start=today` |
| `time` (today) | `dawn`, `day`, `dusk`, `night` |
| `empty=1`, `past=1`, `allDone=1` (today) | special states |
| `auto=1` (auto), `replied=1` (card), `demo=1` (review, preview, cards) | special states |

Contact sheets of all screens are in `docs/screens/`. Tapping the sun on Today changes the time of day. That is only for the prototype: the real sky follows the clock.

## First use

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `welcome` | Welcome | `/start/welcome` | `code`, `packs`, `restore` |  |
| `restore` | Restore | `/start/restore` | `signin` |  |
| `packs` | Choose packs | `/start/packs` | `prayset` if the prayer pack is chosen, else `remask` |  |
| `prayset` | Prayer times | `/start/prayset` | `remask` |  |
| `remask` | Allow reminders | `/start/remask` | `today` |  |
| `signin` | Sign in | `/start/signin` | `profile` |  |

## Today

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `today` | Today | `/today` | `card`, `cardmine`, `inbox`, `review`, `routine`, `steps`, `templates`, `timer` | `add`, `alldone`, `excuse`, `log` |
| `inbox` | Notifications | `/today/inbox` | `card`, `cardmine`, `confirm`, `recap`, `suggested` |  |
| `timer` | Study timer | `/today/timer` | `today` |  |
| `steps` | One step at a time | `/today/steps` | `today` |  |
| `templates` | Ready routines | `/today/templates` | `pack`, `ramadan` |  |
| `pack` | Inside a pack | `/today/pack` | `today` |  |
| `routine` | Routine page | `/today/routine` | `edit`, `goals`, `planwho` | `pause` |
| `edit` | Edit routine | `/today/edit` | back | `dates`, `zone` |
| `event` | Task or date | `/today/event` | `today` | `dates` |
| `outside` | Reminders and widget | `/today/outside` | `card`, `review` |  |

## Daily updates

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `review` | Finish your day | `/updates/review` | `auto`, `preview`, `today` |  |
| `preview` | Preview before sending | `/updates/preview` | `cardmine` |  |
| `cardmine` | Your sent update | `/updates/cardmine` | `review`, `today` |  |
| `card` | Someone's day | `/updates/card` | `people`, `safereport` |  |
| `cards` | All daily updates | `/updates/cards` | `auto`, `card`, `cardmine` |  |
| `auto` | Daily update settings | `/updates/auto` | `preview` |  |

## Calendar

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `calendar` | Calendar | `/calendar` | `fill`, `insights` | `add`, `calmore` |
| `insights` | Insights | `/calendar/insights` | `goals`, `milestones`, `recap`, `routine` |  |
| `goals` | Goals | `/calendar/goals` | back | `goal` |
| `milestones` | Milestones | `/calendar/milestones` | back |  |
| `recap` | Week recap | `/calendar/recap` | `calendar` |  |
| `fill` | Fill in several days | `/calendar/fill` | `calendar` |  |
| `makeup` | Make-up prayers | `/calendar/makeup` | back |  |
| `ramadan` | Ramadan | `/calendar/ramadan` | back | `hijri` |

## People and plans

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `people` | People | `/people` | `cards`, `childhome`, `code`, `person`, `planwho`, `safe` | `add` |
| `person` | A person you help | `/people/person` | `card`, `cards`, `pmanage`, `suggest`, `timer` | `kind` |
| `pmanage` | Plan settings | `/people/pmanage` | `edit`, `suggest` | `leave` |
| `planwho` | Make a plan 1: who | `/people/planwho` | `childnew`, `planpick` |  |
| `planpick` | Make a plan 2: routines | `/people/planpick` | `plantimes` | `own` |
| `plantimes` | Make a plan 3: times | `/people/plantimes` | `planinvite` | `ptime` |
| `planinvite` | Make a plan 4: invite | `/people/planinvite` | `planpending` |  |
| `planpending` | Waiting for an answer | `/people/planpending` | `people`, `planinvite`, `planpick` |  |
| `code` | Enter an invite code | `/people/code` | `accept` |  |
| `accept` | Accept a plan | `/people/accept` | `today` |  |
| `suggest` | Suggest a routine | `/people/suggest` | `person` |  |
| `suggested` | A suggestion for you | `/people/suggested` | `edit`, `today` |  |
| `safe` | Who can see my day | `/people/safe` | `auto`, `safereport` | `leave` |
| `safereport` | Report or block | `/people/safereport` | `people` |  |
| `childnew` | Add a child | `/people/childnew` | `childhome` |  |
| `childhome` | Child profile | `/people/childhome` | `child`, `confirm`, `edit`, `planinvite` |  |
| `child` | Child mode | `/people/child` | `childhome` |  |
| `confirm` | Confirm steps | `/people/confirm` | `childhome` |  |

## Settings and legal

| ID | Screen | Route | Leads to | Opens sheets |
| --- | --- | --- | --- | --- |
| `settings` | Settings | `/settings` | `about`, `auto`, `datas`, `helps`, `langs`, `legalp`, `looks`, `prays`, `privs`, `profile`, `rems`, `safe`, `terms` |  |
| `profile` | Profile | `/settings/profile` | `del1`, `langs` |  |
| `looks` | Appearance | `/settings/looks` | back |  |
| `langs` | Language and region | `/settings/langs` | back | `week`, `zone` |
| `rems` | Reminders | `/settings/rems` | `remcheck` |  |
| `remcheck` | Reminder check | `/settings/remcheck` | back |  |
| `prays` | Prayer and Hijri | `/settings/prays` | `makeup`, `prayset`, `ramadan` | `adjust`, `hijri` |
| `privs` | Privacy and security | `/settings/privs` | `safe`, `safereport` |  |
| `datas` | Data and backup | `/settings/datas` | `del1`, `restore` | `backup`, `clear` |
| `del1` | Delete account 1 | `/settings/del1` | `del2`, `settings` |  |
| `del2` | Delete account 2 | `/settings/del2` | `del3`, `settings` |  |
| `del3` | Account deleted | `/settings/del3` | `welcome` |  |
| `helps` | Help and support | `/settings/helps` | `report` |  |
| `report` | Write to us | `/settings/report` | `helps` |  |
| `about` | About | `/settings/about` | `health`, `legalp`, `lic`, `newv`, `terms` |  |
| `newv` | What is new | `/settings/newv` | back |  |
| `legalp` | Privacy Policy | `/settings/legalp` | back |  |
| `terms` | Terms of Use | `/settings/terms` | back |  |
| `health` | Health notice | `/settings/health` | back |  |
| `lic` | Open-source licences | `/settings/lic` | back |  |

## Sheets

| ID | Sheet | Leads to |
| --- | --- | --- |
| `add` | Quick add | `edit`, `event`, `planwho`, `templates` |
| `log` | Log a routine | `edit`, `routine` |
| `excuse` | Write an excuse | closes |
| `alldone` | Everything done | `review` |
| `kind` | Kind word | closes |
| `calmore` | More menu | `fill`, `goals`, `makeup`, `milestones`, `ramadan`, `recap` |
| `pause` | Pause | closes |
| `goal` | New goal | closes |
| `dates` | Choose a date | closes |
| `zone` | Time zone | closes |
| `week` | Week starts on | closes |
| `hijri` | Hijri date | closes |
| `adjust` | Adjust minutes | closes |
| `own` | Write your own | closes |
| `ptime` | ptime | closes |
| `leave` | Are you sure? | `people` |
| `backup` | Save a backup | closes |
| `clear` | Clear this phone? | closes |
