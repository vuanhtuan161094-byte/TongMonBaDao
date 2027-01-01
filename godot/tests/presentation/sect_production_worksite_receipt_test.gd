extends SceneTree

# A snapshot describes the next job. Its selected item cannot identify a
# warehouse settlement. Preserve exact quantities and explicit event labels.
var failures := 0

func _init() -> void:
    call_deferred("_run")

func _run() -> void:
    var cue := SectProductionWorksiteCue.new()
    root.add_child(cue)
    await process_frame

    cue.display({
        "heading":"Mỏ · Thanh Thiết",
        "worker":"Đệ tử QA",
        "detail":"Mẻ ×2 · Chờ nhập kho",
        "display_detail":"×2 · chờ kho",
        "received":0,
        "progress":100.0,
        "active":true,
        "waiting":true
    })
    cue.show_delivered(2)
    _check(cue.receipt.text == "+2 → Kho", "Aggregate receipt attributed a delivery to the selected ore.")
    _check(cue.receipt.tooltip_text == "+2 đơn vị sản xuất đã nhập kho (tổng)", "Aggregate tooltip lost the exact settled total.")

    cue.display({
        "heading":"Linh Điền · 1/2 ô",
        "worker":"Đệ tử QA",
        "detail":"Thường ×9 · Chờ nhập kho",
        "display_detail":"Thanh Linh Thảo ×9 · chờ kho",
        "received":0,
        "progress":100.0,
        "active":true,
        "waiting":true
    })
    cue.show_delivered(9)
    _check(cue.receipt.text == "+9 → Kho", "Field receipt inferred a crop or plot count from the panel.")
    # The active map sends a settlement dictionary, not an amount alone.
    cue.show_receipt({"text":"+300 đv → Kho","detail":"+300 đv V3 đã nhập kho (tổng)",
        "icon":"resources/cargo","exact_amount":300,"unit_schema":3})
    _check(cue.receipt.text == "+300 đv → Kho" and cue.receipt.tooltip_text == "+300 đv V3 đã nhập kho (tổng)",
        "Map cue lost exact V3 delivery units.")
    cue.show_receipt({"text":"+2 → Kho","detail":"+2 Thanh Thiết · đã nhập kho (đơn vị V3)",
        "resource_id":"thanh_thiet","amount":2})
    _check(cue.receipt.tooltip_text == "+2 Thanh Thiết · đã nhập kho (đơn vị V3)",
        "Explicit settlement label was overwritten with the prospective crop.")
    var previous_receipt := cue.receipt.text
    cue.show_delivered(0)
    _check(cue.receipt.text == previous_receipt, "A zero delivery must not replace the prior receipt.")

    if failures == 0:
        print("SECT PRODUCTION WORKSITE RECEIPT TEST PASS checks=6")
    else:
        printerr("SECT PRODUCTION WORKSITE RECEIPT TEST FAIL failures=%d" % failures)
    cue.queue_free()
    await process_frame
    quit(0 if failures == 0 else 1)

func _check(condition: bool, message: String) -> void:
    if not condition:
        failures += 1
        printerr("FAIL: "+message)
