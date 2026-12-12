"""Edit the Brewfile in place without losing its sections and comments.

  brewfile.py add    <Brewfile> <kind> <name> [mas-id]
  brewfile.py remove <Brewfile> <kind> <name-or-mas-id>
  brewfile.py has    <Brewfile> <kind> <name-or-mas-id>

kind: tap | brew | cask | mas | vscode | uv. New entries go at the end of the matching section.
Exit status: 0 changed / present, 3 nothing to do / absent.
"""
import re
import sys

SECTIONS = {
    "tap": "Taps",
    "brew": "Command-line tools",
    "cask": "Apps: development",
    "mas": "Mac App Store",
    "vscode": "VS Code extensions",
    "uv": "Python CLI tools",
}


def entry_re(kind, key):
    if kind == "mas":
        # match by id or by name
        return re.compile(r'^mas "(?:[^"]*)", id: %s\b|^mas "%s",' % (re.escape(key), re.escape(key)))
    return re.compile(r'^%s "%s"' % (kind, re.escape(key)))


def find(lines, kind, key):
    rx = entry_re(kind, key)
    return [i for i, line in enumerate(lines) if rx.search(line)]


def add(lines, kind, name, mas_id=None):
    if find(lines, kind, mas_id if kind == "mas" else name):
        return False
    entry = 'mas "%s", id: %s' % (name, mas_id) if kind == "mas" else '%s "%s"' % (kind, name)
    title = SECTIONS[kind]
    # a section title sits right under a ===== line (formula descriptions can start the same way)
    header = next((i for i, l in enumerate(lines)
                   if i > 0 and lines[i - 1].startswith("#=") and l.startswith("# " + title)), None)
    if header is None:  # section missing: create it at the end
        lines += ["", "#" + "=" * 78, "# " + title, "#" + "=" * 78, entry]
        return True
    start = header + 2  # skip the closing ===== line
    end = next((i for i in range(start, len(lines)) if lines[i].startswith("#=")), len(lines))
    while end > start and not lines[end - 1].strip():
        end -= 1  # insert before the blank line that separates sections
    lines.insert(end, entry)
    return True


def remove(lines, kind, key):
    hits = find(lines, kind, key)
    for i in reversed(hits):
        del lines[i]
        # drop the one-line description `brew bundle dump --describe` puts above formulae
        if i > 1 and lines[i - 1].startswith("# ") and not lines[i - 2].startswith("#="):
            del lines[i - 1]
    return bool(hits)


def main():
    action, path, kind, key = sys.argv[1:5]
    if kind not in SECTIONS:
        sys.exit("unknown kind: " + kind)
    with open(path) as f:
        lines = f.read().splitlines()
    if action == "has":
        sys.exit(0 if find(lines, kind, key) else 3)
    if action == "add":
        changed = add(lines, kind, key, sys.argv[5] if len(sys.argv) > 5 else None)
    elif action == "remove":
        changed = remove(lines, kind, key)
    else:
        sys.exit("unknown action: " + action)
    if changed:
        with open(path, "w") as f:
            f.write("\n".join(lines) + "\n")
    sys.exit(0 if changed else 3)


if __name__ == "__main__":
    main()
