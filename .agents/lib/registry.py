#!/usr/bin/env python3
"""Tiny JSON task registry for the agent swarm. No third-party deps.

Usage:
  registry.py FILE add ID key=value ...      # create task (fails if ID exists and is active)
  registry.py FILE get ID [FIELD]            # print whole task as JSON, or one field
  registry.py FILE set ID key=value ...      # update fields (value 'null' clears)
  registry.py FILE remove ID
  registry.py FILE ids [STATUS ...]          # list task ids, optionally filtered by status
  registry.py FILE table                     # human-readable overview
"""
import json, os, sys, time, tempfile

ACTIVE = {"running", "pr_open", "ready"}


def load(path):
    if not os.path.exists(path):
        return []
    with open(path) as f:
        txt = f.read().strip()
    return json.loads(txt) if txt else []


def save(path, tasks):
    d = os.path.dirname(os.path.abspath(path))
    fd, tmp = tempfile.mkstemp(dir=d, prefix=".registry-")
    with os.fdopen(fd, "w") as f:
        json.dump(tasks, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, path)


def parse_kv(pairs):
    out = {}
    for p in pairs:
        k, _, v = p.partition("=")
        if v == "null":
            out[k] = None
        elif v.lstrip("-").isdigit():
            out[k] = int(v)
        elif v in ("true", "false"):
            out[k] = v == "true"
        else:
            out[k] = v
    return out


def find(tasks, tid):
    for t in tasks:
        if t.get("id") == tid:
            return t
    return None


def main(argv):
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    path, cmd, rest = argv[1], argv[2], argv[3:]
    tasks = load(path)

    if cmd == "add":
        tid, kv = rest[0], parse_kv(rest[1:])
        old = find(tasks, tid)
        if old and old.get("status") in ACTIVE:
            print(f"task {tid} already active ({old['status']})", file=sys.stderr)
            return 1
        if old:
            tasks.remove(old)
        t = {"id": tid, "startedAt": int(time.time()), "status": "running", "attempts": 1}
        t.update(kv)
        tasks.append(t)
        save(path, tasks)
    elif cmd == "get":
        t = find(tasks, rest[0])
        if not t:
            return 1
        if len(rest) > 1:
            v = t.get(rest[1])
            print("" if v is None else v)
        else:
            print(json.dumps(t, indent=2, ensure_ascii=False))
    elif cmd == "set":
        t = find(tasks, rest[0])
        if not t:
            print(f"no task {rest[0]}", file=sys.stderr)
            return 1
        for k, v in parse_kv(rest[1:]).items():
            if v is None:
                t.pop(k, None)
            else:
                t[k] = v
        save(path, tasks)
    elif cmd == "remove":
        t = find(tasks, rest[0])
        if t:
            tasks.remove(t)
            save(path, tasks)
    elif cmd == "ids":
        want = set(rest)
        for t in tasks:
            if not want or t.get("status") in want:
                print(t["id"])
    elif cmd == "table":
        if not tasks:
            print("(no tasks)")
        now = time.time()
        for t in tasks:
            age = int((now - t.get("startedAt", now)) / 60)
            pr = f"PR #{t['pr']}" if t.get("pr") else "no PR"
            print(f"{t['id']:<28} {t.get('agent',''):<7} {t.get('status',''):<9} "
                  f"try {t.get('attempts',1)}  {pr:<9} {age} min  {t.get('note','')}")
    else:
        print(__doc__, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
