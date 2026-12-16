# Worker and process checks

The [205 archived entries](workers-members.json) in [workers.tar.gz](workers.tar.gz) cover ten owned worker fixtures and two process overlays. Product 54dc721fd911bc3b068bcbe5d5f832781fb34ba6 was bound to the tested ARM64 image 5dd51d76b23437a15428dd109a07cacd686283d4c3dd0e2e80ae03788bd9e469. Each worker fixture checked the staged context against the image build context excluding the extra Alembic configuration, checked the live runner identity and verified teardown. The transport and credential tests used synthetic inputs and recording receivers. The credential probe had no network and opened zero credential files.

## Receiver observations

Count actual accepted requests separately from durable intent state. The [delivery decision](../../../supero-stack-upgrade/u5-delivery-decision.md) permits duplicate acceptance only when a prior attempt could already have taken effect. No intent used more than three slots. All ordinary first-attempt successes had one acceptance. The expanded matrix had nine intents with more than one acceptance. In every case the earlier acceptance was followed by a lost reply or process interruption.

| Expanded scenario family | Intents | Send attempts | Receiver acceptances |
| --- | ---: | ---: | ---: |
| Workout history | 11 | 24 | 11 |
| Comment | 11 | 24 | 13 |
| Mention | 11 | 25 | 13 |
| Total | 33 | 73 | 37 |

Twenty intents ended accepted, eight unknown and five failed. Eight exhausted three attempts with no receiver acceptance, four failed and four unknown. A missed push remains possible. The separate basic matrix had 12 intents, 25 attempts and 13 acceptances. Neither run measured device delivery.

In the expanded run, the 66 initial duplicate messages and 33 terminal redeliveries each received one acknowledgement. The two live observations 265.27 ms apart bracketed the terminal redeliveries. Slots, posts, acceptances and state remained equal on all 33 intents. The pending counts ended at zero. Recovery covered crash, busy and drained queues, legacy handoff, Redis backout and backlog. Both drain and backlog finished with three zero counters.

Both internal dev and prod projections ran the application reloader and worker processes with no published ports. Both refused nine stale or invalid configurations and returned two HTTP 206 responses with a view delta of two during coordinated restart. Cleanup removed the owned containers, internal networks and volumes. These checks do not establish provider, device or production readiness.
