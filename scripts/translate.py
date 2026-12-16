#!/usr/bin/env python3
"""Keep the README and the app's text translated, using the Claude API.

    ANTHROPIC_API_KEY=... python3 scripts/translate.py            # README + app strings
    ANTHROPIC_API_KEY=... python3 scripts/translate.py readme     # README only
    ANTHROPIC_API_KEY=... python3 scripts/translate.py strings    # app strings only
    add --force to retranslate everything

English is the source for both:
  * README.md                                   -> README.<lang>.md
  * Localization/en.lproj/Localizable.strings   -> Localization/<lproj>/Localizable.strings
  * Localization/en.lproj/InfoPlist.strings     -> Localization/<lproj>/InfoPlist.strings

Only what changed is sent for translation. Each README translation records a hash of the
English it was made from, and Localization/translation-state.json records the English
text of every app string at its last translation. Hand edits to a translated app string
are kept until its English text changes.

GitHub Actions runs this on every push to main that touches the English files
(.github/workflows/translate.yml). Standard library only; no packages to install.
"""
import hashlib, json, os, re, sys, urllib.request, urllib.error

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODEL = os.environ.get("TRANSLATE_MODEL", "claude-sonnet-5-5")

# README suffix, name shown in the language bar, app .lproj folder, name given to the model
LANGS = [
    ("zh-TW", "繁體中文", "zh-Hant", "Traditional Chinese as written in Taiwan"),
    ("zh-CN", "简体中文", "zh-Hans", "Simplified Chinese as written in mainland China"),
    ("ja",    "日本語",   "ja",      "Japanese"),
    ("ko",    "한국어",   "ko",      "Korean"),
    ("es",    "Español",  "es",      "Spanish"),
    ("fr",    "Français", "fr",      "French"),
    ("de",    "Deutsch",  "de",      "German"),
]

BAR_START, BAR_END = "<!-- LANGUAGES:START -->", "<!-- LANGUAGES:END -->"


# ---------------------------------------------------------------- Claude API

def ask_claude(prompt: str) -> str:
    key = os.environ.get("ANTHROPIC_API_KEY")
    if not key:
        sys.exit("ANTHROPIC_API_KEY is not set.")
    body = json.dumps({
        "model": MODEL,
        "max_tokens": 16000,
        "messages": [{"role": "user", "content": prompt}],
    }).encode()
    req = urllib.request.Request(
        "https://api.anthropic.com/v1/messages", data=body, method="POST",
        headers={"x-api-key": key, "anthropic-version": "2023-06-01",
                 "content-type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=600) as r:
            data = json.load(r)
    except urllib.error.HTTPError as e:
        sys.exit(f"Claude API error {e.code}: {e.read().decode(errors='replace')}")
    if data.get("stop_reason") == "max_tokens":
        sys.exit("Translation was cut off (max_tokens). Split the README or raise max_tokens.")
    return "".join(b.get("text", "") for b in data["content"] if b.get("type") == "text")


# ---------------------------------------------------------------- README

def language_bar(current: str) -> str:
    items = ["**English**" if current == "en" else "[English](README.md)"]
    for code, name, _, _ in LANGS:
        items.append(f"**{name}**" if code == current else f"[{name}](README.{code}.md)")
    return f"{BAR_START}\n{' · '.join(items)}\n{BAR_END}"

def strip_bar(text: str) -> str:
    return re.sub(re.escape(BAR_START) + r".*?" + re.escape(BAR_END) + r"\n*", "", text, flags=re.S)

def translate_readme(force: bool) -> None:
    src_path = os.path.join(ROOT, "README.md")
    source = strip_bar(open(src_path, encoding="utf-8").read()).strip() + "\n"
    digest = hashlib.sha256(source.encode()).hexdigest()[:16]
    marker = f"<!-- translated-from: {digest} -->"

    # Keep the English README's language bar current (rewritten only if it differs).
    full = open(src_path, encoding="utf-8").read()
    wanted = language_bar("en") + "\n\n" + source
    if full != wanted:
        open(src_path, "w", encoding="utf-8").write(wanted)

    for code, _, _, lang_name in LANGS:
        out_path = os.path.join(ROOT, f"README.{code}.md")
        if not force and os.path.exists(out_path) and marker in open(out_path, encoding="utf-8").read():
            print(f"README.{code}.md is up to date")
            continue
        print(f"Translating README into {lang_name}…")
        prompt = f"""Translate this GitHub README for a macOS app from English into {lang_name}.

Rules:
- Keep the Markdown structure exactly: headings, lists, emphasis, tables, links.
- Do not translate code blocks, inline code, file names, URLs, keyboard shortcuts or the
  product names KeynoteWebpage, Keynote, macOS, Xcode, AppleScript, WebKit, JupyterLab.
- For macOS menus and settings, use the names Apple uses in that language's macOS and
  Keynote (for example the localized names of System Settings, Privacy & Security,
  Automation, Play, In Window, Format, Style, Slideshow).
- Write natural, clear technical prose, not a word-for-word rendering.
- Reply with the translated Markdown only: no preamble, no code fence around it.

README:
{source}"""
        translated = ask_claude(prompt).strip()
        translated = re.sub(r"^```(?:markdown|md)?\n(.*)\n```$", r"\1", translated, flags=re.S)
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(f"{marker}\n{language_bar(code)}\n\n{translated}\n")


# ---------------------------------------------------------------- app strings

LINE = re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";\s*$')

def unescape(s):  return s.replace('\\n', '\n').replace('\\"', '"').replace('\\\\', '\\')
def escape(s):    return s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n')

def read_strings(path):
    out = {}
    if os.path.exists(path):
        for line in open(path, encoding="utf-8"):
            m = LINE.match(line.strip())
            if m:
                out[unescape(m.group(1))] = unescape(m.group(2))
    return out

def write_strings(path, header, keys, table):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(header)
        for k in keys:
            if k in table:
                f.write(f'"{escape(k)}" = "{escape(table[k])}";\n')

def translate_strings(force: bool) -> None:
    loc = os.path.join(ROOT, "Localization")
    state_path = os.path.join(loc, "translation-state.json")
    state = json.load(open(state_path)) if os.path.exists(state_path) else {}

    for filename in ("Localizable.strings", "InfoPlist.strings"):
        en_path = os.path.join(loc, "en.lproj", filename)
        en = read_strings(en_path)
        keys = list(en)
        header = open(en_path, encoding="utf-8").read().split('"', 1)[0]   # keep the comment block
        seen = state.setdefault(filename, {})
        changed = {k for k in keys if force or seen.get(k) != en[k]}

        for code, _, lproj, lang_name in LANGS:
            path = os.path.join(loc, f"{lproj}.lproj", filename)
            table = read_strings(path)
            todo = {k: en[k] for k in keys if k in changed or k not in table}
            if todo:
                print(f"{lproj}/{filename}: translating {len(todo)} string(s) into {lang_name}…")
                prompt = f"""Translate these user-interface strings of a macOS menu-bar app into {lang_name}.

Rules:
- Keep every format placeholder (%@, %ld, %d) exactly as is.
- Keep product names (KeynoteWebpage, Keynote, AppleScript) untranslated.
- Use the wording Apple uses in {lang_name} macOS for standard items
  (Edit, Undo, Redo, Cut, Copy, Paste, Select All, Cancel, System Settings,
  Privacy & Security, Automation).
- Keep them short like menu items and buttons; keep "…" and "→" where used.
- Reply with one JSON object mapping each key to its translation, and nothing else.

{json.dumps(todo, ensure_ascii=False, indent=1)}"""
                reply = ask_claude(prompt).strip()
                reply = re.sub(r"^```(?:json)?\n(.*)\n```$", r"\1", reply, flags=re.S)
                result = json.loads(reply)
                for k in todo:
                    if k not in result:
                        sys.exit(f"Missing key {k} in {lang_name} reply")
                    for ph in re.findall(r"%(?:@|l?d)", en[k]):
                        if ph not in result[k]:
                            sys.exit(f"{lang_name} translation of {k} lost placeholder {ph}")
                table.update({k: result[k] for k in todo})
            # Drop keys removed from English, keep English key order.
            write_strings(path, header, keys, table)

        state[filename] = {k: en[k] for k in keys}

    with open(state_path, "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write("\n")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    force = "--force" in sys.argv
    what = args[0] if args else "all"
    if what in ("all", "readme"):
        translate_readme(force)
    if what in ("all", "strings"):
        translate_strings(force)
