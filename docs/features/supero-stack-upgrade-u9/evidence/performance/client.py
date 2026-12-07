"""Fixed normal API workload for a generated U9 instance on container loopback."""
import concurrent.futures
import http.client
import json
import math
import threading
import time


def worker(index, barrier):
    connection = http.client.HTTPConnection("127.0.0.1", 8888, timeout=2)
    email = f"u9-{index}@example.invalid"
    routine = [{"sets": [2, 1], "exercise": "synthetic"}]
    payload = json.dumps({"id": index, "user_email": email, "routinedatas": routine})
    output = []
    barrier.wait()
    start = time.monotonic()
    for i in range(200):
        # Two workers at 10 requests/s each. The first 50 per worker warm the API.
        scheduled = start + i / 10
        time.sleep(max(0, scheduled - time.monotonic()))
        method, path = (
            ("GET", f"/api/workout/{email}"),
            ("PUT", "/api/workout"),
            ("GET", "/api/history"),
            ("GET", "/api/v1"),
        )[i % 4]
        begin = time.monotonic()
        status, valid = 0, False
        try:
            connection.request(method, path, body=payload if method == "PUT" else None,
                               headers={"Content-Type": "application/json"} if method == "PUT" else {})
            response = connection.getresponse()
            status = response.status
            body = json.loads(response.read())
            if path == "/api/history":
                valid = body == []
            elif path == "/api/v1":
                valid = body == {"message": "hello from Backend"}
            else:
                valid = body["id"] == index and body["user_email"] == email and body["routinedatas"] == routine
        except (OSError, http.client.HTTPException, ValueError, KeyError, TypeError):
            connection.close()
        finish = time.monotonic()
        output.append([index, i, method, path, status, bool(status == 200 and valid),
                       round((begin - scheduled) * 1000, 3), round((finish - begin) * 1000, 3)])
    connection.close()
    return output


def main():
    barrier = threading.Barrier(2)
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as executor:
        jobs = [executor.submit(worker, idx, barrier) for idx in (1, 2)]
        rows = [row for job in jobs for row in job.result()]
    timed = [r for r in rows if r[1] >= 50]
    warm = [r for r in rows if r[1] < 50]
    latencies = sorted(r[-1] for r in timed)
    print(json.dumps({"warmup_count": len(warm), "warmup_errors": sum(not r[5] for r in warm),
                      "measured_count": len(timed), "measured_errors": sum(not r[5] for r in timed),
                      "p95_ms": latencies[math.ceil(0.95 * len(latencies))-1], "rows": rows}))


if __name__ == "__main__":
    main()
