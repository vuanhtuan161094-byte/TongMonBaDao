"""Focused tests for the recovered metadata-only tool (no Godot or source assets)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from catalog_core import normalize_animation, portable_record


class CatalogCoreTests(unittest.TestCase):
    def row(self, metadata, size=(20, 40)):
        return {"record_id": "fixture", "source_id": "fixture", "filename": "fixture.webp",
                "sha256": "a" * 64, "bytes": 1, "size_px": list(size), "metadata": metadata}

    def test_grid_explicit_timing(self):
        animation, status = normalize_animation(self.row({"n": 2, "d": 2, "w": 10, "h": 20,
                                                           "ax": 5, "ay": 10, "ms": 56}))
        self.assertEqual(status, "ANIMATION_DATA_COMPLETE_ENGINE_PENDING")
        self.assertEqual(animation["frame_ms"], 56)

    def test_bad_grid_dimensions(self):
        _, status = normalize_animation(self.row({"n": 3, "d": 2, "w": 10, "h": 20,
                                                  "ax": 5, "ay": 10, "ms": 56}))
        self.assertEqual(status, "GRID_DIMENSION_MISMATCH")

    def test_invalid_timing_never_plays(self):
        animation, status = normalize_animation(self.row({"n": 2, "d": 2, "w": 10, "h": 20,
                                                           "ax": 5, "ay": 10, "ms": "unknown"}))
        self.assertEqual(status, "GEOMETRY_COMPLETE_TIMING_MISSING")
        self.assertNotIn("frame_ms", animation)

    def test_unverified_interval(self):
        animation, status = normalize_animation(self.row({"rects": [0, 0, 10, 10, 5, 5],
                                                           "interval": 80}))
        self.assertEqual(status, "GEOMETRY_COMPLETE_TIMING_UNVERIFIED")
        self.assertNotIn("frame_ms", animation)

    def test_zero_width_is_invalid(self):
        _, status = normalize_animation(self.row({"rects": [0, 0, 0, 10, 5, 5], "frameMs": 40}))
        self.assertEqual(status, "RECT_BOUNDS_INVALID")

    def test_rect_count_mismatch_is_invalid(self):
        _, status = normalize_animation(self.row({"rects": [0, 0, 10, 10, 5, 5],
                                                  "frames": 2, "dirs": 1, "frameMs": 40}))
        self.assertEqual(status, "RECT_METADATA_INVALID")

    def test_bad_size_does_not_raise(self):
        _, status = normalize_animation(self.row({}, (20,)))
        self.assertEqual(status, "METADATA_PARTIAL")

    def test_static_texture_is_not_animation(self):
        row = portable_record(self.row(None))
        self.assertEqual(row["catalog_status"], "NO_METADATA_STATIC_TEXTURE")
        self.assertIsNone(row["animation"])
        self.assertEqual(row["texture_path"], "textures/" + "a" * 64 + ".webp")


if __name__ == "__main__":
    unittest.main()
