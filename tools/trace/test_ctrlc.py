#!/usr/bin/env python3
# trace test: SIGINT to the whole group (what Ctrl-C does) ends trace AND the traced program; SIGTERM to trace alone kills the program too (EXITKILL)
import os, signal, subprocess, sys, time
T = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_out", "trace")
def alive(pid):
    try:
        os.kill(pid, 0)
        return open("/proc/%d/stat" % pid).read().split()[2] != "Z"
    except (ProcessLookupError, FileNotFoundError):
        return False
def children(pid):
    out = subprocess.run(["ps", "-o", "pid=,ppid="], capture_output=True, text=True).stdout
    return [int(l.split()[0]) for l in out.splitlines() if l.split() and int(l.split()[1]) == pid]
def case(sig, whole_group):
    p = subprocess.Popen([T, "sleep", "30"], stderr=subprocess.DEVNULL, start_new_session=True)
    time.sleep(1.0)
    kids = children(p.pid)
    if whole_group: os.killpg(p.pid, sig)
    else: os.kill(p.pid, sig)
    try: p.wait(timeout=3)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL); print("FAIL: trace did not end"); return 1
    time.sleep(0.5)
    left = [k for k in kids if alive(k)]
    if not kids: print("FAIL: no traced child found"); return 1
    if left:
        for k in left: os.kill(k, signal.SIGKILL)
        print("FAIL: the traced program is still running"); return 1
    return 0
if any(l.startswith("TracerPid:") and l.split()[1] != "0" for l in open("/proc/self/status")):
    print("test_ctrlc: skipped (this shell is itself traced, e.g. by proot, which takes the signals first)"); sys.exit(0)
bad = case(signal.SIGINT, True) + case(signal.SIGTERM, False)
print("test_ctrlc: ok" if bad == 0 else "test_ctrlc: FAILED")
sys.exit(bad)
