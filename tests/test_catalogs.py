import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
heroes = json.loads((root / "data/heroes.json").read_text(encoding="utf-8"))
items = json.loads((root / "data/items.json").read_text(encoding="utf-8"))

assert len(heroes) == 24, f"expected 24 heroes, got {len(heroes)}"
assert len({hero["id"] for hero in heroes}) == 24, "hero IDs must be unique"
assert all(len(hero["abilities"]) == 4 for hero in heroes), "every hero must have exactly four abilities"
all_abilities = [ability for hero in heroes for ability in hero["abilities"]]
assert len(all_abilities) == 96, f"expected 96 abilities, got {len(all_abilities)}"
assert len({ability["id"] for ability in all_abilities}) == 96, "ability IDs must be unique"
assert len(items) == 100, f"expected 100 items, got {len(items)}"
assert len({item["id"] for item in items}) == 100, "item IDs must be unique"
print("Catalogs OK: 24 heroes, 96 abilities, 100 items")
