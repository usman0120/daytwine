"""Builds the web pages in firebase/public from firebase/site and docs/legal.

  python tool/build_site.py             for looking at them
  python tool/build_site.py --release   stops while a fact is missing

`firebase deploy --only hosting` runs the second one by itself.
"""

import html
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "firebase/site"
OUT = ROOT / "firebase/public"

facts = dict(
    re.findall(r"this\.(\w+) = '([^']*)'", (ROOT / "lib/app/app_facts.dart").read_text("utf8"))
)
BRACKETS = {
    "[YOUR SUPPORT EMAIL]": "supportEmail",
    "[YOUR NAME OR COMPANY]": "operator",
    "[LEGAL NAME]": "operator",
    "[ADDRESS]": "address",
    "[YOUR COUNTRY]": "country",
    "[DATE]": "legalDate",
    "[PERIOD]": "reportsKept",
}


def fill(text):
    for bracket, name in BRACKETS.items():
        text = text.replace(bracket, facts.get(name) or bracket)
    return text


def page(title, body, *, script="", english=False, index=True, tag=""):
    links = "".join(
        f'<a href="/{to}" data-say="{key}">{name}</a>'
        for to, key, name in [
            ("privacy", "privacy", "Privacy Policy"),
            ("terms", "terms", "Terms of Use"),
            ("health", "health", "Health notice"),
            ("delete", "deletion", "Delete account"),
        ]
    )
    return f"""<!DOCTYPE html>
<html lang="en"{" data-english" if english else ""}>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
{"" if index else '<meta name="robots" content="noindex">'}
<link rel="icon" href="/icon.svg" type="image/svg+xml">
<link rel="stylesheet" href="/look.css">
{tag}<script type="module" src="/words.js"></script>
{script}
</head>
<body>
<main>
<p class="name">Daytwine</p>
{body}
<footer>{links}</footer>
</main>
</body>
</html>
"""


def legal(name):
    """Headings, paragraphs and lists are all these texts use."""
    out, title, open_list = [], "", False
    text = fill((ROOT / f"docs/legal/{name}.md").read_text("utf8"))
    text = text.replace("## Details the website version should add", "## Details")
    for line in text.splitlines():
        safe = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", html.escape(line, quote=False))
        if open_list and not line.startswith("- "):
            out.append("</ul>")
            open_list = False
        if line.startswith("# "):
            title = line[2:]
            out.append(f"<h1>{safe[2:]}</h1>")
        elif line.startswith("## "):
            out.append(f"<h2>{safe[3:]}</h2>")
        elif line.startswith("- "):
            if not open_list:
                out.append("<ul>")
                open_list = True
            out.append(f"<li>{safe[2:]}</li>")
        elif line and not line.startswith(">"):
            out.append(f"<p>{safe}</p>")
    if open_list:
        out.append("</ul>")
    return page(f"{title}, Daytwine", "\n".join(out), english=True)


store = facts.get("store")
get = f'<a class="button" href="{html.escape(store)}" data-say="get">Get it on Google Play</a>' if store else ""

home = page(
    "Daytwine",
    f"""<h1 data-say="home.title">Keep your day, and help someone keep theirs</h1>
<p data-say="home.what">Daily routines, prayers, water and reading in one place. It works without internet, and you need no account.</p>
<p data-say="home.share">If you like, show your routine to someone you trust, or make one for a person who accepts it themselves.</p>
{get}""",
)

invite = page(
    "You have an invite in Daytwine",
    f"""<div id="whole" hidden>
<h1 data-say="invite.title">You have an invite in Daytwine</h1>
<p data-say="invite.what">In the app you see everything first, and then decide yourself. Nothing is shared yet.</p>
<a class="button" id="open" data-say="invite.open">Open in Daytwine</a>
{get}
<div class="card">
<p class="quiet" data-say="invite.type">Or open People in the app, then "I have a code", and type this:</p>
<p class="code" id="code"></p>
<p class="quiet" data-say="invite.days">The code works once, for seven days.</p>
</div>
</div>
<div id="broken" hidden><h1 data-say="invite.wrong">This link is not complete. Ask the person to send it again.</h1></div>""",
    script='<script type="module" src="/invite.js"></script>',
    index=False,
)

SDK = "12.4.0"
help_line = facts.get("supportEmail")
google = "" if facts.get("googleClientId") else " hidden"
delete = page(
    "Delete your Daytwine account",
    f"""<h1 data-say="delete.title">Delete your Daytwine account</h1>
<p data-say="delete.app">In the app: Settings, Profile, Delete account. Save a copy first if you want one.</p>
<p data-say="delete.web">Without the app: sign in here.</p>
<div class="card">
<form id="sign" data-step="sign">
<label><span data-say="delete.email">Email</span><input id="email" type="email" autocomplete="username" dir="ltr" required></label>
<label><span data-say="delete.password">Password</span><input id="password" type="password" autocomplete="current-password" dir="ltr" required></label>
<button data-say="delete.in">Sign in</button>
<button type="button" class="second" id="google" data-say="delete.google"{google}>Sign in with Google</button>
<button type="button" class="second" id="forgot" data-say="delete.forgot">Forgot the password? Get a link by email</button>
</form>
<div data-step="sure" hidden>
<p><strong id="who" dir="ltr"></strong></p>
<p data-say="delete.sure">This cannot be undone. Delete this account?</p>
<button id="yes" data-say="delete.yes">Delete account</button>
<button class="second" id="no" data-say="delete.no">Keep it</button>
</div>
<p data-step="done" hidden data-say="delete.done">Your account is deleted.</p>
<p id="note" role="status"></p>
</div>
<h2 data-say="delete.gone.title">What is deleted</h2>
<p data-say="delete.gone">Your account, profile, personal routines and history, the plans you follow, and the updates you sent.</p>
<h2 data-say="delete.kept.title">What stays</h2>
<p data-say="delete.kept">The history of people you helped, because it belongs to them. Your name is removed from it.</p>
<h2 data-say="delete.phone.title">On your phone</h2>
<p data-say="delete.phone">Remove the app, or choose Settings, Data and backup, Clear this phone. Do it first, so that the phone sends nothing again.</p>
{f'<p><a href="mailto:{help_line}">{help_line}</a></p>' if help_line else ""}""",
    script='<script type="module" src="/delete.js"></script>',
    tag="".join(
        f'<script defer src="/__/firebase/{SDK}/firebase-{part}-compat.js"></script>\n'
        for part in ("app", "auth", "firestore")
    ),
)

missing = page("Daytwine", '<h1 data-say="missing">This page was not found</h1>', index=False)

if OUT.exists():
    shutil.rmtree(OUT)
(OUT / ".well-known").mkdir(parents=True)
for name, text in {
    "index": home,
    "invite": invite,
    "delete": delete,
    "404": missing,
    "privacy": legal("privacy-policy"),
    "terms": legal("terms-of-use"),
    "health": legal("health-notice"),
}.items():
    (OUT / f"{name}.html").write_text(text, "utf8", newline="\n")
for file in SITE.iterdir():
    shutil.copy(file, OUT)
for font in ("ReadexPro.ttf", "NotoSansArabic.ttf"):
    shutil.copy(ROOT / "assets/fonts" / font, OUT)

# The keys that may open the invite links: SHA-256 of the signing keys.
keys = json.loads((ROOT / "firebase/app_keys.json").read_text("utf8"))
links = [
    {
        "relation": ["delegate_permission/common.handle_all_urls"],
        "target": {
            "namespace": "android_app",
            "package_name": "com.daytwine.app",
            "sha256_cert_fingerprints": keys,
        },
    }
]
(OUT / ".well-known/assetlinks.json").write_text(json.dumps(links, indent=2), "utf8")

wanting = [name for name in ("supportEmail", "operator", "address", "country", "legalDate", "reportsKept") if not facts.get(name)]
if not keys:
    wanting.append("a key in firebase/app_keys.json")
left = [p.name for p in OUT.glob("*.html") if re.search(r"\[[A-Z ]+\]", p.read_text("utf8"))]
if wanting or left:
    print("Still missing:", ", ".join(wanting), "| pages with brackets:", ", ".join(left) or "none")
    if "--release" in sys.argv:
        sys.exit("Fill these in first: docs/release.md")
print("Built", OUT)
