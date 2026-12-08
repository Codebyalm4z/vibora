"""Static validation checks for VIBORA Bandra CSV & SQL import safety."""

from __future__ import annotations

import csv
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SQL_PATH = ROOT / "supabase" / "import" / "import_bandra_cafes.sql"
CAFES_CSV = ROOT / "data" / "import" / "bandra_cafes_import.csv"
MENUS_CSV = ROOT / "data" / "import" / "bandra_cafe_menus_import.csv"
PHOTOS_CSV = ROOT / "data" / "import" / "bandra_cafe_photos_import.csv"


def _extract_temp_columns(sql: str, table_name: str) -> list[str]:
    match = re.search(
        rf"create temp table {re.escape(table_name)}\s*\((.*?)\)\s*on commit drop;",
        sql,
        re.S,
    )
    assert match, f"Missing temp table definition: {table_name}"
    return [line.strip().split()[0] for line in match.group(1).splitlines() if line.strip()]


def _extract_statements(sql: str, prefix: str) -> list[str]:
    results = []
    start = 0
    while True:
        idx = sql.find(prefix, start)
        if idx == -1:
            break
        end = sql.find(";\n", idx)
        assert end != -1, f"Unterminated SQL block: {prefix}"
        results.append(" ".join(sql[idx : end + 1].split()))
        start = end + 2
    assert results, f"Missing SQL block: {prefix}"
    return results


def _load_csv(path: pathlib.Path, expected_cols: list[str]) -> list[dict[str, str]]:
    with path.open("r", encoding="utf-8", newline="") as handle:
        rows = list(csv.reader(handle))
    assert rows, f"Empty CSV file: {path}"
    assert rows[0] == expected_cols, f"Header mismatch in {path}: {rows[0]} != {expected_cols}"
    for line_no, row in enumerate(rows[1:], start=2):
        assert len(row) == len(expected_cols), (
            f"Column count mismatch in {path} line {line_no}: {len(row)} != {len(expected_cols)}"
        )
    return [dict(zip(rows[0], r)) for r in rows[1:]]


def main() -> int:
    sql = SQL_PATH.read_text(encoding="utf-8")

    # 1. Balanced SQL structure & transaction markers.
    assert sql.count("(") == sql.count(")"), "Unbalanced parentheses in SQL"
    assert "begin;" in sql and sql.strip().endswith("commit;"), "Missing transaction wrapper"
    assert "set local search_path = public, extensions;" in sql

    # 2. CSV alignment, counts, and unchanged initial verification state.
    cafes = _load_csv(CAFES_CSV, _extract_temp_columns(sql, "staging_bandra_cafes"))
    menus = _load_csv(MENUS_CSV, _extract_temp_columns(sql, "staging_bandra_cafe_menus"))
    photos = _load_csv(PHOTOS_CSV, _extract_temp_columns(sql, "staging_bandra_cafe_photos"))

    assert len(cafes) == 5, f"Expected 5 cafe rows, found {len(cafes)}"
    assert len(menus) == 122, f"Expected 122 menu rows, found {len(menus)}"
    assert len(photos) == 0, f"Expected 0 photo rows, found {len(photos)}"

    for cafe in cafes:
        assert cafe["is_verified"] == "false", f"{cafe['slug']} must stay is_verified=false"
        assert cafe["is_published"] == "false", f"{cafe['slug']} must stay is_published=false"

    for item in menus:
        assert item["menu_last_verified_at"] == "", "Menu rows must not claim Bandra verification"

    # 3. Overwrite & downgrade protection rules in import_bandra_cafes.sql.
    cafes_update = _extract_statements(sql, "update public.cafes c")[0]
    assert "c.is_verified or coalesce(" in cafes_update, "Missing monotonic is_verified protection"
    assert "c.is_published or coalesce(" in cafes_update, "Missing monotonic is_published protection"
    assert "c.is_featured or coalesce(" in cafes_update, "Missing monotonic is_featured protection"
    assert "when c.is_verified or c.is_published" in cafes_update, (
        "Missing last_verified_at preservation for verified/published cafes"
    )
    assert "(c.is_verified = false and c.is_published = false)" in cafes_update, (
        "Missing verified/published cafe guard on UPDATE public.cafes"
    )

    checked = 1  # update public.cafes
    for block_prefix in (
        "insert into public.cafe_station_links",
        "insert into public.cafe_collection_links",
        "update public.cafe_facilities cf",
        "update public.cafe_sources cs",
        "insert into public.cafe_sources",
        "insert into public.cafe_menus",
        "insert into public.cafe_menu_items",
        "update public.cafe_photos cp",
        "insert into public.cafe_photos",
    ):
        for idx, stmt in enumerate(_extract_statements(sql, block_prefix), start=1):
            assert "c.is_verified = false and c.is_published = false" in stmt, (
                f"Missing verified/published cafe protection in {block_prefix} (#{idx})"
            )
            checked += 1

    facilities_update = _extract_statements(sql, "update public.cafe_facilities cf")[0]
    assert "else cf.last_verified_at" in facilities_update, (
        "Missing cafe_facilities.last_verified_at blank-CSV preservation"
    )

    menus_update = _extract_statements(sql, "update public.cafe_menus m")[0]
    assert "m.last_verified_at is null" in menus_update, "Missing cafe_menus.last_verified_at guard"
    assert "m.source_origin = 'official_menu'" in menus_update, (
        "Missing curator/owner menu origin guard on cafe_menus UPDATE"
    )
    assert "m.source_origin in ('curator_verified', 'owner_submitted')" in menus_update, (
        "Missing source_origin downgrade protection on cafe_menus UPDATE"
    )
    checked += 1

    items_update = _extract_statements(sql, "update public.cafe_menu_items mi")[0]
    assert "c.is_verified = false" in items_update and "c.is_published = false" in items_update, (
        "Missing verified/published parent cafe protection on cafe_menu_items UPDATE"
    )
    assert "m.last_verified_at is null" in items_update, (
        "Missing verified menu timestamp protection on cafe_menu_items UPDATE"
    )
    assert "m.source_origin = 'official_menu'" in items_update, (
        "Missing manually verified menu origin protection on cafe_menu_items UPDATE"
    )
    assert "nullif(trim(sm.menu_last_verified_at), '') is not null" in items_update, (
        "Missing verified incoming timestamp requirement for overriding verified menu items"
    )
    checked += 1

    photos_update = _extract_statements(sql, "update public.cafe_photos cp")[0]
    assert "cp.is_approved or coalesce(" in photos_update, (
        "Missing monotonic is_approved protection on cafe_photos UPDATE"
    )

    print(
        "ALL PROTECTION & CSV VALIDATIONS PASSED: "
        f"cafes={len(cafes)}, menus={len(menus)}, photos={len(photos)}, "
        f"verified_guards={checked}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
