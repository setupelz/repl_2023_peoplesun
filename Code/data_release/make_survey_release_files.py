"""Build de-identified v2 files from the Harvard Dataverse v1.2 originals (doi:10.7910/DVN/GTNEJD).

Drops the free-text enumerator `comment` column from peoplesun_ent_anon.csv (it names
settlements), and the per-EA WorldPop population `wpop` and household estimate `hhs` (wpop divided
by state household size) from eaidgeokey_anon.csv: with public WorldPop they match most EAs to a
single H3 cell of the sample frame, and no table or figure uses them. Every other file and every
other cell is copied unchanged. The EA key is also written to Data/raw/survey/eaidgeokey_eas_anon.csv,
the name the archive's scripts read, with LF line endings.
Run: python -I Code/data_release/make_survey_release_files.py  (from the archive root)
"""
import csv, hashlib, shutil, sys
from pathlib import Path

SRC, DST = Path("_local/dataverse_v1.2"), Path("_local/dataverse_v2")
DROP = {"peoplesun_ent_anon.csv": ["comment"], "eaidgeokey_anon.csv": ["wpop", "hhs"]}
DST.mkdir(exist_ok=True)
csv.field_size_limit(sys.maxsize)
for f in sorted(SRC.iterdir()):
    if f.name in DROP:
        raw = f.read_bytes()
        eol = "\r\n" if b"\r\n" in raw[:5000] else "\n"
        with f.open(newline="", encoding="utf-8") as fi, (DST / f.name).open("w", newline="", encoding="utf-8") as fo:
            r = csv.reader(fi); w = csv.writer(fo, lineterminator=eol)
            head = next(r); keep = [i for i, c in enumerate(head) if c not in DROP[f.name]]
            w.writerow([head[i] for i in keep]); n = 0
            for row in r:
                w.writerow([row[i] for i in keep]); n += 1
        print(f"{f.name}: dropped {DROP[f.name]}, {n} rows, {len(keep)} columns")
    else:
        shutil.copy2(f, DST / f.name)
# The archive's copy of the EA key (GitHub name), same cells as v2, LF line endings.
with (DST / "eaidgeokey_anon.csv").open(newline="", encoding="utf-8") as fi, \
        Path("Data/raw/survey/eaidgeokey_eas_anon.csv").open("w", newline="", encoding="utf-8") as fo:
    csv.writer(fo, lineterminator="\n").writerows(csv.reader(fi))
print("Data/raw/survey/eaidgeokey_eas_anon.csv written from _local/dataverse_v2/eaidgeokey_anon.csv")
for f in sorted(DST.glob("*.*")):
    if f.suffix in (".csv", ".xlsx"):
        print(hashlib.md5(f.read_bytes()).hexdigest(), f.name)
