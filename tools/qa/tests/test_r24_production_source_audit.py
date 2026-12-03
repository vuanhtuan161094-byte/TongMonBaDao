import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from r24_production_source_audit import audit, const_map, top_keys


class SourceAuditTests(unittest.TestCase):
    def test_comments_are_not_resource_ids(self):
        text = 'const DEFINITIONS := {\n    "real": {},\n    # "fake": {},\n}'
        self.assertEqual(top_keys(const_map(text, "DEFINITIONS")), {"real"})

    def test_missing_source_is_not_pass(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(FileNotFoundError):
                audit(Path(tmp))

    def test_r24_routes_and_four_families(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            sim = root / "godot/src/simulation"
            def write(path, text):
                target = sim / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(text, encoding="utf-8")
            write("building/building_system.gd", 'const MINE_ORE_OPTIONS := {\n    "ore": {}\n}\nconst FOREST_MATERIAL_OPTIONS := {\n    "wood": {}\n}')
            write("resource/resource_registry.gd", 'const DEFINITIONS := {\n    "ore": {},\n    "wood": {},\n    "crop": {},\n    "pill": {}\n}')
            write("building/spirit_crop_registry.gd", 'const DEFINITIONS := {\n    "crop": {"output_resource_id": "crop"}\n}\nconst R24_ADVANCED_CROPS := {\n    "advanced": {"output_resource_id": "advanced"}\n}')
            write("building/alchemy_recipe_registry.gd", 'const DEFINITIONS := {\n    "pill": {"output_resource_id": "pill"}\n}')
            write("building/medicine_catalogue_v2.gd", 'const AUTHORED_RECIPE_REALMS := [1, 2]\nconst AUTHORED_BODY_REALMS := [1]\nconst AUTHORED_BREAK_REALMS := [1, 2, 3]')
            result = audit(root)
            self.assertEqual(result["candidate_sources"]["advanced"], ["R24 crop"])
            self.assertEqual(result["candidates_not_in_literal_registry"], ["advanced"])
            self.assertEqual(result["medicine_authored_realms"]["body"], [1])
            self.assertNotIn(30, result["medicine_missing_realm_metadata"]["break"])
            self.assertEqual(result["status"], "STATIC_CANDIDATES_ONLY")


if __name__ == "__main__":
    unittest.main()
