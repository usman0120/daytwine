"""Makes assets/cities.tsv.gz from the GeoNames list of places over 15,000
people (CC BY 4.0, https://www.geonames.org).

  python -I tool/build_cities.py cities15000.zip assets/cities.tsv.gz

One line for each city, the largest first: name, plain name if different,
name in Urdu letters, country, latitude, longitude, time zone.
"""
import gzip
import io
import re
import sys
import zipfile

# Letters that Urdu uses and Arabic does not, and the other way round.
URDU, NOT_URDU = set("ٹڈڑںےہھگپچکیژ"), set("كيةىأإئؤًٌٍَُِّْ")
SCRIPT = re.compile(r"^[؀-ۿ ‌-]+$")
# Parts of cities are listed too, and would show a place twice.
LEFT_OUT = {"PPLX", "PPLH", "PPLQ", "PPLW"}


def urdu_name(names):
    own = [n for n in names if SCRIPT.match(n)]
    if not own:
        return ""
    return max(own, key=lambda n: sum(c in URDU for c in n) - 2 * sum(c in NOT_URDU for c in n))


rows = []
with zipfile.ZipFile(sys.argv[1]) as z, z.open("cities15000.txt") as f:
    for line in io.TextIOWrapper(f, "utf-8"):
        p = line.rstrip("\n").split("\t")
        if p[7] in LEFT_OUT or not p[17]:
            continue
        plain = "" if p[2] == p[1] else p[2]
        rows.append((int(p[14]), [p[1], plain, urdu_name(p[3].split(",")), p[8],
                                  f"{float(p[4]):.3f}", f"{float(p[5]):.3f}", p[17]]))
rows.sort(key=lambda r: (-r[0], r[1]))
text = "".join("\t".join(r) + "\n" for _, r in rows)
with open(sys.argv[2], "wb") as out:
    # No date inside, so the same list always gives the same file.
    out.write(gzip.compress(text.encode(), 9, mtime=0))
print(len(rows), "cities")
