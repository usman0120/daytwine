# Answers for the Google Play forms

They describe version 0.1.0. Check them again whenever something new is sent to the cloud.

## Data safety

**Does the app collect or share user data?** Yes, collected, and only from people who make an account. Nothing is shared with other companies. What a person shows to people they accepted is their own choice and does not count as sharing.

**Encrypted in transit?** Yes. **Can people ask for deletion?** Yes, in the app and at `/delete`.

| Data | Why | Must they give it? |
| --- | --- | --- |
| Name | App functions, account | Only with an account |
| Email address | Account | Only with an account |
| User IDs | Account | Only with an account |
| Health and fitness: health info, fitness info (routines such as medicine reminders, water, walking) | App functions | Only with an account, and only what they add |
| Personal info: religious beliefs (the prayer part) | App functions | Only with an account, and only when turned on |
| Approximate location: the city for prayer times, picked from a list or found once by the phone | App functions | Only with an account, and only when they choose a city |
| Personal info: other (mood) | App functions | Optional |
| Messages: other in-app messages (the note of an update, the reply) | App functions | Optional |
| App activity: other user-generated content (routines, notes, goals) | App functions | Only with an account |

**Not collected:** precise location (the measured position never leaves the phone, only the name of the city), contacts, photos, files, calendar, financial data, advertising ID, device IDs for tracking, analytics, crash logs.

## Declarations

- **Audience:** 16 and over. Not made for children. A child's profile is used by a parent on the parent's phone.
- **Health apps:** activity and habits, medicine reminders. Not a medical device, no diagnosis, no doses.
- **Content rating:** no violence, sex, drugs or gambling. **People interact:** yes, by one short update and one short reply a day between people who accepted each other, with Report and Block.
- **Exact alarms:** the app uses `SCHEDULE_EXACT_ALARM`, which the person allows. No declaration is needed, because it does not use `USE_EXACT_ALARM`.
- **Ads:** none. **In-app purchases:** none. **Government or news app:** no.
- **Test access:** make an account for the reviewers and give it in "App access". Most of the app needs none.
