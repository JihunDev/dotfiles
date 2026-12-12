"""Snapshot preference plists, or diff two snapshots and print `defaults` commands.

Usage: plistdiff.py snapshot <dir>         copy ~/Library/Preferences into <dir>
       plistdiff.py diff <before> <after>  print what changed
Files are read straight from disk (as prefsniff does): asking `defaults` for ~3000 domains
is slow and some domains block. Snapshot files are named after their domain; a leading
"@" marks a -currentHost domain.
Simple values become `defaults write …`; dates, data and nested changes become comments,
because they are usually state rather than settings.
"""
import concurrent.futures
import glob
import os
import shutil
import plistlib
import re
import shlex
import sys

# State that changes on its own: window positions, timestamps, counters, caches
NOISE_KEYS = re.compile(
    r"(NSWindow Frame|NSSplitView|NSTableView|NSToolbar|NSNavPanel|Date|Time|Timestamp|"
    r"LastUpdate|LastCheck|LastRun|LastSeen|Count$|Cache|UUID|Token|Session|"
    r"RecentDocuments|FXRecentFolders|MRU|WindowState|ViewOptions)",
    re.IGNORECASE,
)
NOISE_DOMAINS = re.compile(
    r"^@?(com\.apple\.(knowledge-agent|spotlightknowledge|routined|CallHistory|"
    r"DuetExpertCenter|xpc\.activity2|security\.|ContextStoreAgent|"
    r"suggestions|siri|assistant|commerce|appstore|SoftwareUpdate|"
    r"tipsd|amp\.|iTunes|mediaanalysisd|photoanalysisd|bird|cloudd|CloudKit|"
    r"identityservicesd|ids\.|imagent|madrid|sharingd|dock\.extra|"
    r"universalaccessAuthWarning|TelephonyUtilities|spaces|BezelServices|"
    r"loginwindow|LaunchServices)|ContextStoreAgent|knowledge-agent)",
    re.IGNORECASE,
)


PREFS = os.path.expanduser("~/Library/Preferences")
# Files guarded by privacy permissions (opening them waits on a permission prompt)
PROTECTED = {"com.apple.Music", "com.apple.TV", "com.apple.podcasts", "com.apple.mail"}
OPEN_TIMEOUT = 2  # seconds; anything slower is skipped and reported


def snapshot(out):
    os.makedirs(out, exist_ok=True)
    jobs = []
    for path in sorted(glob.glob(os.path.join(PREFS, "*.plist")) + [os.path.join(PREFS, ".GlobalPreferences.plist")]):
        jobs.append((path, _domain(os.path.basename(path)[: -len(".plist")])))
    # ByHost/<domain>.<hardware UUID>.plist → "@<domain>"
    for path in sorted(glob.glob(os.path.join(PREFS, "ByHost", "*.plist")) + glob.glob(os.path.join(PREFS, "ByHost", ".*.plist"))):
        jobs.append((path, "@" + _domain(os.path.basename(path)[: -len(".plist")].rsplit(".", 1)[0])))
    jobs = [(p, n) for p, n in jobs if n.lstrip("@") not in PROTECTED and os.path.isfile(p)]

    pool = concurrent.futures.ThreadPoolExecutor(max_workers=8)
    futures = {pool.submit(shutil.copyfile, p, os.path.join(out, n)): n for p, n in jobs}
    done, stuck = concurrent.futures.wait(futures, timeout=OPEN_TIMEOUT + len(jobs) / 500)
    for name in sorted(futures[f] for f in stuck):
        print("skipped (no answer): " + name, file=sys.stderr)
    print(len(os.listdir(out)), flush=True)
    sys.stderr.flush()
    os._exit(0)  # do not wait for reads that are stuck behind a permission prompt


def _domain(name):
    return "NSGlobalDomain" if name == ".GlobalPreferences" else name


def load(path):
    try:
        with open(path, "rb") as f:
            data = plistlib.load(f)
        return data if isinstance(data, dict) else {}
    except Exception:
        return {}


def literal(value):
    """`defaults write` type flag and value for a simple value, or None."""
    if isinstance(value, bool):
        return "-bool " + ("true" if value else "false")
    if isinstance(value, int):
        return "-int %d" % value
    if isinstance(value, float):
        return "-float %s" % repr(value)
    if isinstance(value, str):
        return "-string " + shlex.quote(value)
    if isinstance(value, list) and all(isinstance(v, str) for v in value):
        return "-array " + " ".join(shlex.quote(v) for v in value)
    return None


def shown(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    return repr(value)


def prefix(domain):
    if domain.startswith("@"):
        return "defaults -currentHost", domain[1:]
    return "defaults", domain


def main(before_dir, after_dir):
    names = sorted(set(os.listdir(before_dir)) | set(os.listdir(after_dir)))
    out = []
    for name in names:
        if NOISE_DOMAINS.search(name):
            continue
        old = load(os.path.join(before_dir, name))
        new = load(os.path.join(after_dir, name))
        if old == new:
            continue
        cmd, domain = prefix(name)
        d = shlex.quote(domain)
        lines = []
        for key in sorted(set(old) | set(new), key=str):
            if NOISE_KEYS.search(str(key)) or old.get(key) == new.get(key):
                continue
            k = shlex.quote(str(key))
            if key not in new:
                lines.append("%s delete %s %s" % (cmd, d, k))
                continue
            lit = literal(new[key])
            if lit is None:
                kind = type(new[key]).__name__
                lines.append("# %s changed (%s): %s read %s %s" % (key, kind, cmd, d, k))
            else:
                was = "" if key not in old else "   # was " + shown(old[key])
                lines.append("%s write %s %s %s%s" % (cmd, d, k, lit, was))
        if lines:
            out.append("# " + domain + (" (current host)" if name.startswith("@") else ""))
            out.extend(lines)
            out.append("")
    if out:
        print("\n".join(out).rstrip())
        print("\n# Copy what you want into macos/set-defaults.sh, then: dot macos")
    else:
        print("No setting changes found (window positions and timestamps are ignored).")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["snapshot"] and len(args) == 2:
        snapshot(args[1])
    elif args[:1] == ["diff"] and len(args) == 3:
        main(args[1], args[2])
    else:
        sys.exit(__doc__)
