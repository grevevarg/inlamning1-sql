"""
Generate UPDATE statements that give every customer in 05 a phone number and address.

AI-generated companion to generate_names.py (see AI-TJOSAN.md).

  - kund_id 1..N follows the INSERT order in 05 (AUTO_INCREMENT on a fresh database)
  - postnr always starts with the city's real prefix, e.g. Stockholm -> 11xxx
  - customers with the same last name share a household (same address) half the time
  - phone numbers are Swedish mobiles: +467 then 0/2/3/6/9 then 7 digits

Usage:
  python generate_addresses.py                 # writes ../snippets/08-update-kunder-adress.sql
  python generate_addresses.py -o -            # print to stdout instead
  python generate_addresses.py --seed 7
"""

import argparse
import random
import re
from pathlib import Path

SNIPPETS = Path(__file__).resolve().parent.parent / "snippets"

# stad -> first two digits of its postnr
STADER = {
    "Stockholm": "11",
    "Göteborg": "41",
    "Malmö": "21",
    "Uppsala": "75",
    "Linköping": "58",
    "Örebro": "70",
}

GATOR = [
    "Storgatan", "Drottninggatan", "Kungsgatan", "Vasagatan", "Skolgatan",
    "Kyrkogatan", "Järnvägsgatan", "Parkvägen", "Björkvägen", "Ringvägen",
    "Hamngatan", "Tallstigen", "Ekbacken", "Södra vägen",
]

# 070, 072, 073, 076, 079 are the mobile series in use
MOBIL_SERIER = ["0", "2", "3", "6", "9"]


def load_names(path: Path) -> list:
    """Customer names in INSERT order, so index + 1 == kund_id."""
    text = path.read_text(encoding="utf-8")
    names = re.findall(r"INSERT\s+INTO\s+kunder\s*\([^)]*\)\s*VALUES\s*\(\s*[\"']([^\"']+)[\"']", text, re.IGNORECASE)
    if not names:
        raise SystemExit(f"no customers found in {path}")
    return names


def new_address() -> dict:
    stad = random.choice(list(STADER))
    return {
        "adress": f"{random.choice(GATOR)} {random.randint(1, 60)}",
        "postnr": STADER[stad] + f"{random.randint(0, 999):03d}",
        "stad": stad,
    }


def new_phone() -> str:
    return "+467" + random.choice(MOBIL_SERIER) + f"{random.randint(0, 9_999_999):07d}"


def sql_str(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--seed", type=int, default=42, help="same seed = same output (default 42)")
    ap.add_argument("--kunder", type=Path, default=SNIPPETS / "05-insert-kunder.sql")
    ap.add_argument("-o", "--out", default=str(SNIPPETS / "08-update-kunder-adress.sql"),
                    help="output file, '-' for stdout")
    args = ap.parse_args()

    random.seed(args.seed)
    names = load_names(args.kunder)

    households = {}  # last name -> address, so families can share one
    lines = [
        f"-- genererad av python-fill/generate_addresses.py --seed {args.seed}",
        f"-- ger kund_id 1-{len(names)} telefon + adress, kräver att 05 körts på en tom databas",
        "",
        "START TRANSACTION;",
        "",
    ]
    for kund_id, namn in enumerate(names, start=1):
        efternamn = namn.split()[-1]
        if efternamn in households and random.random() < 0.5:
            addr = households[efternamn]
            note = f"  -- samma hushåll som en annan {efternamn}"
        else:
            addr = new_address()
            households.setdefault(efternamn, addr)
            note = ""
        lines.append(
            f"UPDATE kunder SET telefon = {sql_str(new_phone())}, "
            f"adress = {sql_str(addr['adress'])}, postnr = {sql_str(addr['postnr'])}, "
            f"stad = {sql_str(addr['stad'])} WHERE kund_id = {kund_id};  -- {namn}{note}"
        )
    lines += ["", "COMMIT;", ""]

    output = "\n".join(lines)
    if args.out == "-":
        print(output, end="")
    else:
        Path(args.out).write_text(output, encoding="utf-8")
        print(f"wrote {args.out}")


if __name__ == "__main__":
    main()
