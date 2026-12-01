"""
Generate fill data for bestallningar + orderrader.

AI-generated companion to generate_names.py (see AI-TJOSAN.md).

It reads the customers and books that are already in the snippets
instead of re-randomizing, so the orders always point at rows that exist:
  - kund_id 1..N   (AUTO_INCREMENT on a fresh database, one per INSERT in 05)
  - isbn/pris/lagerstatus parsed from 06

Usage:
  python generate_orders.py > ../snippets/07-insert-bestallningar-orderrader.sql
  python generate_orders.py --orders 20 --seed 7
"""

import argparse
import random
import re
from datetime import datetime, timedelta
from decimal import Decimal
from pathlib import Path

SNIPPETS = Path(__file__).resolve().parent.parent / "snippets"

# matches: VALUES ( "isbn", "titel", "forfattare", "genre", pris, lagerstatus, ...
BOOK_RE = re.compile(
    r"""VALUES\s*\(\s*
        ["']([^"']+)["']\s*,\s*     # isbn
        ["'][^"']*["']\s*,\s*       # titel
        ["'][^"']*["']\s*,\s*       # forfattare
        ["'][^"']*["']\s*,\s*       # genre
        ([\d.]+)\s*,\s*             # pris
        (\d+|NULL)                  # lagerstatus
    """,
    re.VERBOSE | re.IGNORECASE,
)

STATUSES = ["ny", "betald", "hanterad", "skickad"]
STATUS_WEIGHTS = [2, 2, 1, 5]  # most historical orders have shipped


def load_books(path: Path) -> dict:
    """isbn -> {"pris": Decimal, "lager": int}. Books with NULL/0 stock can't be sold."""
    books = {}
    for isbn, pris, lager in BOOK_RE.findall(path.read_text(encoding="utf-8")):
        stock = 0 if lager.upper() == "NULL" else int(lager)
        books[isbn] = {"pris": Decimal(pris), "lager": stock}
    if not books:
        raise SystemExit(f"no books found in {path}")
    return books


def count_customers(path: Path) -> int:
    n = len(re.findall(r"INSERT\s+INTO\s+kunder\b", path.read_text(encoding="utf-8"), re.IGNORECASE))
    if n == 0:
        raise SystemExit(f"no customers found in {path}")
    return n


def sql_dt(dt: datetime) -> str:
    return f"'{dt:%Y-%m-%d %H:%M:%S}'"


def generate(n_orders: int, n_customers: int, books: dict, start: datetime):
    orders, rows = [], []
    # spread orders over ~60 days, strictly increasing so ordernummer and created_at agree
    t = start
    for ordernummer in range(1, n_orders + 1):
        in_stock = [isbn for isbn, b in books.items() if b["lager"] > 0]
        if not in_stock:
            break  # bosse is sold out, stop generating

        t += timedelta(hours=random.randint(2, 30), minutes=random.randint(0, 59))
        kund_id = random.randint(1, n_customers)

        # 1-3 *different* books per order: (ordernummer, isbn) is the PK
        picks = random.sample(in_stock, k=min(len(in_stock), random.randint(1, 3)))
        total = Decimal("0.00")
        for isbn in picks:
            antal = random.randint(1, min(2, books[isbn]["lager"]))
            books[isbn]["lager"] -= antal
            pris = books[isbn]["pris"]  # snapshot of current price
            total += pris * antal
            rows.append((ordernummer, isbn, pris, antal))

        status = random.choices(STATUSES, weights=STATUS_WEIGHTS)[0]
        # 'ny' has never been touched, everything else was updated after creation
        updated = None if status == "ny" else t + timedelta(hours=random.randint(1, 72))
        orders.append((ordernummer, t, kund_id, total, status, updated))
    return orders, rows


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--orders", type=int, default=12, help="how many orders (default 12)")
    ap.add_argument("--seed", type=int, default=42, help="same seed = same output (default 42)")
    ap.add_argument("--kunder", type=Path, default=SNIPPETS / "05-insert-kunder.sql")
    ap.add_argument("--bocker", type=Path, default=SNIPPETS / "06-insert-bocker.sql")
    ap.add_argument("--no-stock-update", action="store_true",
                    help="don't emit UPDATE bocker SET lagerstatus = ...")
    args = ap.parse_args()

    random.seed(args.seed)
    books = load_books(args.bocker)
    original_stock = {isbn: b["lager"] for isbn, b in books.items()}
    n_customers = count_customers(args.kunder)
    orders, rows = generate(args.orders, n_customers, books, start=datetime(2026, 10, 1, 9, 0))

    print(f"-- genererad av python-fill/generate_orders.py --orders {args.orders} --seed {args.seed}")
    print(f"-- {len(orders)} beställningar, {len(rows)} orderrader, kund_id 1-{n_customers}")
    print("-- kräver att 05 och 06 körts på en tom databas (kund_id börjar på 1)")
    print()
    print("START TRANSACTION;")
    print()
    print("-- beställningar först, orderrader har FK mot ordernummer")
    for nr, created, kund, total, status, updated in orders:
        upd = sql_dt(updated) if updated else "NULL"
        print(
            "INSERT INTO bestallningar (ordernummer, created_at, kund_id, totalbelopp, orderstatus, updated_at) "
            f"VALUES ({nr}, {sql_dt(created)}, {kund}, {total:.2f}, '{status}', {upd});"
        )
    print()
    print("-- orderrader: pris = snapshot av bocker.pris, totalbelopp = SUM(pris * antal)")
    for nr, isbn, pris, antal in rows:
        print(f"INSERT INTO orderrader (ordernummer, isbn, pris, antal) VALUES ({nr}, '{isbn}', {pris:.2f}, {antal});")

    if not args.no_stock_update:
        print()
        print("-- dra av sålda böcker från lagret")
        for isbn, b in books.items():
            sold = original_stock[isbn] - b["lager"]
            if sold:
                print(f"UPDATE bocker SET lagerstatus = lagerstatus - {sold} WHERE isbn = '{isbn}';")

    print()
    print("COMMIT;")


if __name__ == "__main__":
    main()
