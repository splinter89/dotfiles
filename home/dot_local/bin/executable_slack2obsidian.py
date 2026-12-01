#!/usr/bin/env python3
"""Slackdump zip -> folder of Obsidian-ready markdown.

usage: slack_to_obsidian.py <export.zip> <out_dir> [--channel NAME]
                            [--no-youtube] [--cache yt_cache.json]
       slack_to_obsidian.py --enrich-only <vault_dir>   (fix existing notes in place)

Steps: unzip -> one note per day (threads nested under parent, attachments
copied and embedded) -> fix code fences -> unwrap code blocks that only hold
links -> enrich YouTube links.
Re-running overwrites notes in <out_dir>.
"""
import argparse, html, json, re, shutil, sys, tempfile, time
import urllib.parse, urllib.request, zipfile
from collections import defaultdict
from datetime import datetime
from pathlib import Path

# ---------------------------------------------------------------- slack -> md


def fmt(text):
    # code spans/blocks are literal: undo Slack's auto-links, no bold/strike
    parts = re.split(r"(```.*?```|`[^`\n]+`)", text, flags=re.S)
    out = []
    for i, p in enumerate(parts):
        if i % 2:
            p = re.sub(r"<(https?://[^|>]+)\|([^>]+)>", r"\2", p)
            p = re.sub(r"<(https?://[^>]+)>", r"\1", p)
        else:
            p = re.sub(r"<@[A-Z0-9]+(\|[^>]*)?>", "@me", p)
            p = re.sub(r"<(https?://[^|>]+)\|([^>]+)>", r"[\2](\1)", p)
            p = re.sub(r"<(https?://[^>]+)>", r"\1", p)
            p = re.sub(r"(?<![\w*])\*(?!\s)([^*\n]+?)(?<!\s)\*(?![\w*])", r"**\1**", p)
            p = re.sub(r"(?<!\w)~(?!\s)([^~\n]+?)(?<!\s)~(?!\w)", r"~~\1~~", p)
        out.append(p)
    return html.unescape("".join(out))


def local(ts):
    return datetime.fromtimestamp(float(ts))


def attach(m, root, att_dir):
    links = []
    for fl in m.get("files", []) or []:
        fid, name = fl.get("id"), fl.get("name") or fl.get("title") or "file"
        if not fid:
            continue
        found = []
        for p in root.rglob(f"*{fid}*"):
            found += [p] if p.is_file() else [x for x in p.rglob("*") if x.is_file()]
        for p in found[:1]:
            dest = att_dir / (f"{fid}-{p.name}" if fid not in p.name else p.name)
            if not dest.exists():
                shutil.copy2(p, dest)
            links.append(f"![[{dest.name}]]")
        if not found:
            links.append(f"*(missing attachment: {name})*")
    return links


def day_notes(chan, root, att_dir):
    """Return ({date: markdown}, message_count)."""
    msgs = {}
    for f in sorted(chan.glob("*.json")):
        try:
            data = json.loads(f.read_text(encoding="utf-8"))
        except Exception:
            continue
        if isinstance(data, list):
            for m in data:
                if "ts" in m and m.get("subtype") not in ("channel_join", "channel_leave"):
                    msgs[m["ts"]] = m

    replies, top = defaultdict(list), []
    for ts, m in sorted(msgs.items(), key=lambda x: float(x[0])):
        tts = m.get("thread_ts")
        if tts and tts != ts and tts in msgs:
            replies[tts].append(m)
        else:
            top.append(m)

    days = defaultdict(list)
    for m in top:
        days[local(m["ts"]).date()].append(m)

    notes = {}
    for day, ms in sorted(days.items()):
        lines = [f"# {day}", ""]
        for m in ms:
            lines += [f"## {local(m['ts']):%H:%M}", "", fmt(m.get("text", ""))]
            lines += [""] + attach(m, root, att_dir)
            for r in replies.get(m["ts"], []):
                body = fmt(r.get("text", "")) + "".join(
                    "\n" + a for a in attach(r, root, att_dir))
                body = re.sub(r"\n(?=[^\n])", "\n  ", body)
                lines += ["", f"- **{local(r['ts']):%Y-%m-%d %H:%M}** {body}"]
            lines.append("")
        notes[day] = "\n".join(lines)
    return notes, len(msgs)


# ---------------------------------------------------------------- fix fences


def fix_fences(s):
    """Slack writes ```text```; Obsidian needs the fences on their own lines."""
    s = re.sub(r"^([ \t]*)```(?!vid\s*$)(?=[^\s`])",
               lambda m: f"{m[1]}```\n{m[1]}", s, flags=re.M)
    s = re.sub(r"^([ \t]*)(.*[^\s`])```[ \t]*$",
               lambda m: f"{m[1]}{m[2]}\n{m[1]}```", s, flags=re.M)
    return s


OPEN = re.compile(r"^[ \t]*```")
BARE = re.compile(r"^[ \t]*```[ \t]*$")
URL_LINE = re.compile(r"^[ \t]*https?://\S+[ \t]*$")


def unwrap_link_blocks(text):
    """A plain code block whose lines are all links (or blank) becomes one link per line."""
    lines, out, i = text.split("\n"), [], 0
    while i < len(lines):
        if not OPEN.match(lines[i]):
            out.append(lines[i])
            i += 1
            continue
        j = i + 1
        while j < len(lines) and not BARE.match(lines[j]):
            j += 1
        links = [l for l in lines[i + 1:j] if l.strip()]
        if BARE.match(lines[i]) and j < len(lines) and links \
                and all(URL_LINE.match(l) for l in links):
            indent = re.match(r"[ \t]*", lines[i]).group(0)
            out += [indent + l.strip() for l in links]
        else:
            out += lines[i:j + 1]
        i = j + 1
    return "\n".join(out)


# ---------------------------------------------------------------- youtube

YT = re.compile(
    r"https?://(?:www\.|m\.)?(?:youtube\.com/(?:watch\?(?:[^\s)]*&)?v=|shorts/|live/|embed/)"
    r"|youtu\.be/)([\w-]{11})[^\s)`]*")
LINK = re.compile(r"\[([^\]]+)\]\(([^)\s]+)\)")
PREFIX = re.compile(r"^(\s*(?:[-*]\s+)?(?:\*\*[^*]+\*\*\s*)?)")

cache, cache_path = {}, Path("yt_cache.json")


def meta(vid):
    if vid in cache:
        return cache[vid]
    url = f"https://www.youtube.com/watch?v={vid}"
    api = "https://www.youtube.com/oembed?format=json&url=" + urllib.parse.quote(url, safe="")
    try:
        with urllib.request.urlopen(api, timeout=15) as r:
            d = json.load(r)
    except Exception as e:
        print(f"  ! {vid}: {e}")
        return None
    cache[vid] = {
        "title": " ".join(d.get("title", "").split()),
        "author": " ".join(d.get("author_name", "").split()),
        "author_url": d.get("author_url", ""),
    }
    cache_path.write_text(json.dumps(cache, ensure_ascii=False, indent=1), "utf-8")
    time.sleep(0.3)
    return cache[vid]


def block(vid, m, indent):
    body = [
        "```vid",
        f"https://www.youtube.com/watch?v={vid}",
        f"Title: {m['title']}",
        f"Author: {m['author']}",
        f"Thumbnail: https://i.ytimg.com/vi/{vid}/mqdefault.jpg",
        f"AuthorUrl: {m['author_url']}",
        "```",
    ]
    return [indent + l for l in body]


def _norm(s):
    s = s.strip().rstrip("…").rstrip(".").strip()
    return re.sub(r"^https?://(www\.)?", "", s)


def _same(text, url):
    t, u = _norm(text), _norm(url)
    return t == u or (len(t) >= 4 and ("." in t or "/" in t) and u.startswith(t))


def clean_links(line):
    parts = re.split(r"(`[^`\n]*`)", line)  # leave inline code alone
    return "".join(
        p if i % 2 else LINK.sub(
            lambda g: g.group(2) if _same(g.group(1), g.group(2)) else g.group(0), p)
        for i, p in enumerate(parts))


def following_ids(lines, i):
    """Video IDs of vid blocks already sitting right below line i."""
    ids, j = set(), i + 1
    while True:
        while j < len(lines) and not lines[j].strip():
            j += 1
        if not (j < len(lines) and lines[j].lstrip().startswith("```vid")):
            break
        if j + 1 < len(lines):
            m = YT.search(lines[j + 1])
            if m:
                ids.add(m.group(1))
        j += 1
        while j < len(lines) and not lines[j].lstrip().startswith("```"):
            j += 1
        j += 1
    return ids


DUP = re.compile(r"^([ \t]*```vid\n.*?^[ \t]*```[ \t]*\n)(?:[ \t]*\n)*\1", re.M | re.S)


def dedupe_blocks(text):
    """Collapse identical vid blocks that sit back to back."""
    while True:
        new = DUP.sub(r"\1", text)
        if new == text:
            return text
        text = new


def enrich(text):
    lines = text.split("\n")
    out, fenced = [], False
    for i, line in enumerate(lines):
        if line.lstrip().startswith("```"):
            if line.count("```") % 2 == 1:
                fenced = not fenced
            out.append(line)
            continue
        if fenced:
            out.append(line)
            continue
        line = clean_links(line).rstrip()
        pre = PREFIX.match(line).group(1)
        rest = line[len(pre):].strip()
        ids = [m.group(1) for m in YT.finditer(line)]
        if not ids:
            out.append(line)
            continue
        is_bullet = bool(re.match(r"\s*[-*]\s", pre))
        lead = re.match(r"\s*", pre).group(0)
        indent = lead + ("  " if is_bullet else "")
        bare = YT.fullmatch(rest) is not None
        have = following_ids(lines, i)
        blocks = []
        for vid in dict.fromkeys(ids):
            if vid in have:
                continue
            m = meta(vid)
            if m:
                blocks += block(vid, m, indent)
        if not blocks:
            out.append(line)
        elif bare and not is_bullet and not pre.strip():
            out += blocks
        elif bare:
            out.append(pre.rstrip())
            out += blocks
        else:
            out.append(line)
            out += blocks
    return "\n".join(out)


# ---------------------------------------------------------------- main


def find_channels(root):
    day_json = re.compile(r"\d{4}-\d{2}-\d{2}\.json")
    return sorted(
        p for p in root.rglob("*")
        if p.is_dir() and p.name != "__uploads"
        and any(day_json.fullmatch(f.name) for f in p.glob("*.json")))


def main():
    global cache, cache_path
    ap = argparse.ArgumentParser()
    ap.add_argument("zip", nargs="?")
    ap.add_argument("out", nargs="?")
    ap.add_argument("--enrich-only", metavar="DIR",
                    help="no zip: unwrap link blocks + enrich YouTube in existing .md files in DIR")
    ap.add_argument("--channel", help="channel folder name (e.g. DJBB4BF9D)")
    ap.add_argument("--no-youtube", action="store_true", help="skip YouTube enrichment")
    ap.add_argument("--cache", default="yt_cache.json")
    a = ap.parse_args()

    cache_path = Path(a.cache)
    if cache_path.exists():
        cache = json.loads(cache_path.read_text("utf-8"))

    if a.enrich_only:
        changed = 0
        for f in Path(a.enrich_only).rglob("*.md"):
            if ".obsidian" in f.parts:
                continue
            src = f.read_text("utf-8")
            new = unwrap_link_blocks(dedupe_blocks(src))
            if not a.no_youtube:
                new = enrich(new)
            if new != src:
                f.write_text(new, "utf-8")
                changed += 1
                print("updated", f)
        sys.exit(f"{changed} files changed")
    if not (a.zip and a.out):
        ap.error("need <export.zip> <out_dir>, or --enrich-only DIR")

    out = Path(a.out)
    att_dir = out / "attachments"
    out.mkdir(parents=True, exist_ok=True)
    att_dir.mkdir(exist_ok=True)

    with tempfile.TemporaryDirectory() as tmp:
        print("Extracting...")
        with zipfile.ZipFile(a.zip) as z:
            z.extractall(tmp)
        root = Path(tmp)

        chans = find_channels(root)
        if a.channel:
            chans = [c for c in chans if c.name == a.channel]
        if not chans:
            sys.exit("No channel folder with daily JSON files found.")
        if len(chans) > 1:
            names = ", ".join(c.name for c in chans)
            sys.exit(f"Several channels found, pass --channel: {names}")

        print(f"Converting {chans[0].name}...")
        notes, nmsgs = day_notes(chans[0], root, att_dir)

        for n, (day, text) in enumerate(notes.items(), 1):
            text = unwrap_link_blocks(fix_fences(text))
            if not a.no_youtube:
                text = enrich(text)
            text = re.sub(r"(?m)^[ \t]+$", "", text)
            (out / f"{day}.md").write_text(text, encoding="utf-8")
            if n % 100 == 0:
                print(f"  {n}/{len(notes)} notes")

    print(f"Done: {len(notes)} daily notes, {nmsgs} messages -> {out}")


if __name__ == "__main__":
    main()
