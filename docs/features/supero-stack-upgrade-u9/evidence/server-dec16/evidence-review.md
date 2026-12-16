# Independent verification after rebuild and advisory corrections

Session /root/server_evidence reviewed c593e40245427ae53cf5c2155de78a8ce5c4fa71 and returned needs revision, 94/100. [Initial findings and resolution](result.md#rebuild-identities-and-corrected-evidence). The same independent session reviewed the corrections at 38a587ef19904719dd6fc7ad74afc849b52eb8f0. **Corrected evidence PASS, 99/100**.

1. High release blockers. The December 16 scan returned six Critical and 490 High rows per image with 274 distinct IDs. Both arms have identical findings and the same 471 Debian records. Of 202 source queries, 68 returned 1,574 distinct OSV IDs. Exploitability remains unresolved. Strict HTTPX, G3, field and operational gates remain open.
2. Low testability limitation, −1. U6 identification is retrospective. All four retained allocation records agree with their tags and logs. The control suite used the cached graph. The control data and repeated entry used the clean graph. Every candidate run matched the measured candidate. Both observed entries passed the same 52 tests with 20 warnings after both negative sets. All six inventories matched.
3. No scoped evidence blocker. Verified all 19 binding and nine advisory members against scratch, both fresh scanner report hashes, earlier archive and layer bindings and corrected reporting.

| File | SHA-256 |
|---|---|
| result.md | f963e94ce22668601a23b98983ad42b5675332f46384ec709ad38dda88a81ee7 |
| bindings.tar.gz | ab6e1e8113eba789e60529e09ed2abebd15d6a4a1a57fdea7d93928f4e2c2333 |
| bindings.json | 45709a88a9f9b682a3961bd05ace3b20b997d3a0e55d813c81386957ce8e9cf6 |
| advisory.tar.gz | b472c8afb71b53c38ef0e76b843547591aa894f2cfbd79a4ed91936d4d44ee7f |
| fresh-image-advisories.json | f4c868c8af29e4e46fc7ea941676d1f9014c28b10f03db74349367d4ef0bd39c |

Correctness 30, contracts 25, failure handling 20, testability 14, scope 10. Read-only Git, SHA-256, archive, log and JSON checks. No independent Docker, DB, network, provider, runtime or publication execution. Worker, joined and load reviews remain separate.
