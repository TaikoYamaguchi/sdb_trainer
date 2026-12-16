# Reproduction on the unchanged fixture

At d1dc2203d24429ce43031baf9199abe8bb077c03, device.py SHA-256 25e05e46bc429a350c5448ce1e86f35e2e8b048a8b9e7310b6a267467ccf924b passed the 48 existing offline cases. Their synthetic integer percentages missed the [Darwin output format](https://github.com/apple-oss-distributions/top/blob/1e3b6cace1cbca04536cf325da9adc7389a27e8f/globalstats.c#L307-L360). The retrieved globalstats.c SHA-256 is a65d8b0a5863d7e2282becd7aae80241babe706fdbaefda56d82fa91e941afee. The formatter prints an unpadded truncated hundredths field.

| Local user, system, idle fields | Ordinary decimal sum | Darwin total | Original cpu_idle |
| --- | --- | --- | --- |
| 6.46, 3.45, 90.7 | 100.61 | 99.98 | invalid CPU totals |
| 5.2, 2.48, 92.49 | 100.17 | 99.99 | invalid CPU totals |

For each total of 1500, 1600 and 1800 ticks, sweep idle from zero through total inclusive, user floor of half the remainder, system the balance. Format floor of each share times 10000 with divmod by 100 and a literal dot. Use a first line of 100.0, 0.0, 0.0. The control rejected 250 of 1501, 250 of 1601 and 250 of 1801 rows. A fresh local aggregate-only top interval yielded 3.60, 2.3, 94.36. These observations cannot identify the hosted values.

The [earlier log receipt](../health-dec16/hosted.json) matches the retrieved raw job 153349488031 SHA-256 1571af106256bb6fb698f5e7b2795f533daa5a8dec7f3fc322772206244c6193. First sample idle was reported as 3.89%, load 13.09. The second CPU stage failed after 5.71 seconds without another aggregate or diagnostic. Cause unknown. No device creation. Earlier U3 disposal remains unconfirmed.

## Independent control review

Session /root/cpu_control independently executed the Git driver and reconstructed the sweep using quotient and remainder. Control accepted, 100/100 without deductions. High finding on the existing decoder confirmed both errors and all 750 rejects, with true totals 9998–10000. Medium attribution limit confirmed all 23 ordered observations in the 8096-byte raw log and no second metric. The reviewer checked both source hashes above, hosted.json 574fad2dfa0b6f7e2f9b79f817f28d7a059b58ef8efaf5a5d3eb72344e86f740 and scratch control.py 2aec7c2288e29232cd15f9c47c430e0a8667efa9fdf261a00a2f8eb4dd3d2365 with output 1e0d5cbcca49225d16318ebc301be4374ebce91523d0b7f8191e41dccbc84ecb. The session supported a separate correction and did not run CI, access simulators or verify the hosted binary.
