"""Measures SearXNG and Autopsy the same way, on Linux.

    python3 measure.py SEARXNG_SOURCE_FOLDER AUTOPSY_PROGRAM [more options for Autopsy]

SearXNG runs the way its own container runs it: granian, one worker, four threads. Install its
requirements.txt and requirements-server.txt first, and have `granian` in the PATH. Both answer the
same searches from the npm registry, 15 results each, so the amount of work is the same.

Memory is the proportional set size: a page that several processes share counts once.
CPU is the time the processes ran, from /proc. Waiting for the network is not in it.
"""
import json
import os
import random
import signal
import statistics
import subprocess
import sys
import time
import urllib.request

WORDS = ("express react vue lodash axios chalk commander webpack rollup vite eslint prettier jest mocha "
         "moment dayjs uuid debug yargs glob").split()


def tree(pid):
    children = subprocess.run(["pgrep", "-P", str(pid)], capture_output=True, text=True).stdout.split()
    return [pid] + [p for child in children for p in tree(int(child))]


def memory_mb(pid):
    kb = 0
    for p in tree(pid):
        with open(f"/proc/{p}/smaps_rollup") as lines:
            kb += sum(int(line.split()[1]) for line in lines if line.startswith("Pss:"))
    return kb / 1024


def cpu_ms(pid):
    ns = 0
    for p in tree(pid):
        for thread in os.listdir(f"/proc/{p}/task"):
            with open(f"/proc/{p}/task/{thread}/schedstat") as f:
                ns += int(f.read().split()[0])
    return ns / 1e6


def get(url):
    headers = {"User-Agent": "Mozilla/5.0", "Accept": "text/html", "Accept-Language": "en"}
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=30) as answer:
        return answer.read()


def measure(name, command, port):
    base = f"http://127.0.0.1:{port}"
    out = {}
    began = time.time()
    program = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    while True:
        try:
            get(base + "/")
            break
        except OSError:
            if program.poll() is not None:
                sys.exit(f"{name} stopped by itself")
            time.sleep(0.002)
    out["seconds to the first page"] = round(time.time() - began, 3)
    time.sleep(3)
    out["MB when idle"] = round(memory_mb(program.pid), 1)

    for _ in range(10):
        get(base + "/")
    before = cpu_ms(program.pid)
    for _ in range(200):
        get(base + "/")
    out["CPU ms for the home page"] = round((cpu_ms(program.pid) - before) / 200, 3)

    get(base + "/search?q=!npm+warmup&format=json")
    results, waits = 0, []
    before = cpu_ms(program.pid)
    for word in random.sample(WORDS, 8):
        time.sleep(1.5)  # npm limits quicker visitors
        asked = time.time()
        results += len(json.loads(get(f"{base}/search?q=!npm+{word}&format=json"))["results"])
        waits.append(time.time() - asked)
    out["CPU ms for a search"] = round((cpu_ms(program.pid) - before) / 8, 2)
    out["ms for a search, with the network"] = round(statistics.median(waits) * 1000)
    out["results"] = results
    out["MB after the searches"] = round(memory_mb(program.pid), 1)
    program.send_signal(signal.SIGTERM)
    program.wait(40)
    print(name, json.dumps(out, indent=2), flush=True)


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    source, autopsy = sys.argv[1], os.path.abspath(sys.argv[2])
    os.environ.setdefault("SEARXNG_SETTINGS_PATH", os.path.join(here, "settings.yml"))
    measure("searxng", ["granian", "--interface", "wsgi", "--host", "127.0.0.1", "--port", "8080",
                        "--blocking-threads", "4", "--no-ws", "--working-dir", source, "searx.webapp:app"], 8080)
    time.sleep(20)
    measure("autopsy", [autopsy, "serve", "--port", "8866", *sys.argv[3:]], 8866)
