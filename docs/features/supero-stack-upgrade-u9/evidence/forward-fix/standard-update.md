# Standard Android update from 121 to 122

Both Android API 30 emulator cohorts passed the standard two-install regression at `6f387761d92b9d22efb0adeca0e178af8de2eff8`. The original CBC job and the third GCM job each recorded eleven markers across the active and expired synthetic accounts. They covered an old cold start, a closed outage, retry, restore, logout, expiry and cold revoked state. GitHub carried the original CBC success into the later attempts. [Run and attempts](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825314914) · [Raw log hashes, steps and markers](standard-update.json)

| Cohort | Attempt | Result | Device evidence |
| --- | --- | --- | --- |
| CBC | 1 | Passed | [11 markers](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825314914/job/146649990607) |
| GCM | 1 | Failed | GitHub reported lost runner communication during the 122 build. Its log endpoint returned HTTP 404. [Job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825314914/job/146649991529) |
| GCM | 2 | Cancelled | The runner logged a shutdown at 14:19 UTC on December 7. Installation was skipped. The operator later requested cancellation of the stale run. The original shutdown trigger remains unknown. [Job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825314914/job/146692828212) · [Operator timeline](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7485621108) |
| GCM | 3 | Passed | [11 markers](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825314914/job/146719843008) |

The separate three-install recovery test exercised the forward fix at version 123. Physical-device and provider qualification remain open. [Forward-fix results](result.md)
