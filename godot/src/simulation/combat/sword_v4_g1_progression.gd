extends RefCounted
# CSD03 / MP-D01..04=B: candidate G1 family progression primitives.
# No persistent owner, new native skill ID, price, entitlement or combat grant.
# Exact 60h reference is a CALIBRATION profile, not final approved rates.
const REFERENCE_CREDIT_MS := 216000000
const MAX_XP := 100000
const COMMON_SOURCE_ID := "tmb.skill.sword.basic.human"
const FAMILY_REFERENCE_MS := {"F01":9000,"F08":21000,"F10":36000,"F20":48000}
const FAMILY_REALMS := {"F01":[1,11,21],"F08":[8,15,26],"F10":[10,20,30],"F20":[20,30]}
const LEVEL_THRESHOLDS := [
    0, 51, 160, 312, 502, 725, 980, 1264, 1575, 1913,
    2276, 2664, 3075, 3509, 3966, 4444, 4943, 5463, 6003, 6564,
    7143, 7742, 8360, 8996, 9651, 10323, 11013, 11721, 12446, 13187,
    13946, 14721, 15513, 16321, 17145, 17985, 18841, 19712, 20599, 21501,
    22418, 23350, 24298, 25260, 26236, 27227, 28233, 29253, 30287, 31335,
    32397, 33473, 34563, 35666, 36783, 37914, 39058, 40216, 41386, 42570,
    43767, 44978, 46201, 47437, 48685, 49947, 51221, 52508, 53807, 55119,
    56443, 57780, 59129, 60490, 61863, 63249, 64646, 66056, 67477, 68911,
    70356, 71813, 73282, 74762, 76254, 77758, 79273, 80800, 82338, 83887,
    85448, 87020, 88604, 90198, 91804, 93421, 95049, 96689, 98339, 100000
]

static func xp_view(credit_ms: int) -> int:
    # Product <= 2.16e13 is exactly representable in double; floor is exact
    # for these integer operands and bounded quotient.
    return floori(float(clampi(credit_ms,0,REFERENCE_CREDIT_MS))*float(MAX_XP)/float(REFERENCE_CREDIT_MS))

static func level_for_xp(xp: int) -> int:
    var lo := 0
    var hi := LEVEL_THRESHOLDS.size()-1
    var bounded := clampi(xp,0,MAX_XP)
    while lo < hi:
        var mid := floori(float(lo+hi+1)*0.5)
        if int(LEVEL_THRESHOLDS[mid]) <= bounded:
            lo = mid
        else:
            hi = mid-1
    return lo+1

static func first_learn_realm(family_id: String) -> int:
    var gates: Array = FAMILY_REALMS.get(family_id,[])
    return int(gates[0]) if not gates.is_empty() else 0

static func practice_map(family_id: String) -> String:
    var rank := first_learn_realm(family_id)
    return "hunt_r%02d"%rank if rank > 0 else ""

static func practice_candidate(family_id: String, prior_credit_ms: int, prior_clock_ms: int, clock_ms: int, meaningful: bool) -> Dictionary:
    # Pure preview: caller must establish real ownership and meaningful
    # durable root, then apply canonical exact receipt dedup before committing.
    # Absolute practice clock must not reset at encounter/reload; no local
    # battle.now-to-global-clock conversion is assumed here.
    var interval := int(FAMILY_REFERENCE_MS.get(family_id,0))
    if interval <= 0 or prior_credit_ms < 0 or prior_credit_ms > REFERENCE_CREDIT_MS or prior_clock_ms < -1 or clock_ms < 0 or clock_ms > 9007199254740991:
        return {"ok":false,"reason":"invalid_candidate"}
    if not meaningful:
        return {"ok":false,"reason":"not_meaningful"}
    if prior_clock_ms >= 0 and clock_ms < prior_clock_ms:
        return {"ok":false,"reason":"clock_regressed"}
    if prior_clock_ms >= 0 and clock_ms-prior_clock_ms < interval:
        return {"ok":false,"reason":"practice_window"}
    if prior_credit_ms >= REFERENCE_CREDIT_MS:
        return {"ok":false,"reason":"mastery_complete"}
    var next_credit := mini(REFERENCE_CREDIT_MS,prior_credit_ms+interval)
    var xp := xp_view(next_credit)
    return {"ok":true,"credit_ms":next_credit,"last_practice_ms":clock_ms,"xp":xp,"level":level_for_xp(xp)}
