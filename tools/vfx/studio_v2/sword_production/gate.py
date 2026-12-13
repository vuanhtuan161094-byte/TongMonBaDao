#!/usr/bin/env python3
"""Authoring-only queue validator. Checks evidence declarations, never certifies art."""
import json
import re
import sys
from pathlib import Path

GATES = ('G01', 'G02', 'G03', 'G04', 'G05', 'G06', 'G07', 'G08', 'G09', 'G10')
ORDER = ('F01', 'F05', 'F06', 'F07', 'F03', 'F08', 'P02', 'P04', 'P07', 'F10')
REQUIRED = {
    'G01': ('design_blob', 'reference_sha256', 'baseline_sha256', 'rejected_sha256'),
    'G02': ('actor_source_blob', 'weapon_source_blob', 'socket_source_blob', 'anchor_review'),
    'G03': ('master_manifest', 'dark_light_review', 'source_provenance'),
    'G04': ('motion_source', 'key_pose_review', 'release_contact_mapping'),
    'G05': ('composition_source', 'layer_breakdown', 'technique_review'),
    'G06': ('native_sha', 'native_log', 'native_video', 'native_frames'),
    'G07': ('phase_comparison', 'self_review', 'blockers'),
    'G08': ('density_review', 'visibility_review', 'runtime_scope'),
    'G09': ('final_source', 'final_video', 'final_review'),
    'G10': ('owner_decision', 'owner_message_ref'),
}

def validate(s):
    errors = []
    if s.get('production') != 'HOLD' or s.get('save') != 'v5':
        errors.append('Production HOLD and Save v5 must remain unchanged')
    queue = s.get('queue', [])
    if tuple(q.get('id') for q in queue) != ORDER:
        errors.append('Queue differs from the locked S01-first order')
    if sum(q.get('status') == 'ACTIVE' for q in queue) != 1:
        errors.append('Exactly one skill must be ACTIVE')
    seen_active = False
    active = None
    for q in queue:
        status = q.get('status')
        if status == 'ACTIVE':
            active = q
            seen_active = True
        elif (seen_active and status != 'LOCKED') or (not seen_active and status != 'OWNER_APPROVED'):
            errors.append(f"{q.get('id')}: illegal queue state {status}")
        stages = q.get('stages', {})
        if status == 'LOCKED' and stages:
            errors.append(f"{q.get('id')}: locked skill has stage evidence")
        if status in ('ACTIVE', 'OWNER_APPROVED'):
            seen_open = False
            for gate in GATES:
                rec = stages.get(gate, {})
                state = rec.get('status', 'PENDING')
                if state not in ('COMPLETE', 'OPEN', 'BLOCKED', 'PENDING'):
                    errors.append(f"{q.get('id')}/{gate}: unknown stage status")
                if state != 'COMPLETE':
                    seen_open = True
                elif seen_open:
                    errors.append(f"{q.get('id')}/{gate}: skipped earlier stage")
                else:
                    evidence = rec.get('evidence', {})
                    for key in REQUIRED[gate]:
                        if key not in evidence or evidence[key] is None or evidence[key] == '':
                            errors.append(f"{q.get('id')}/{gate}: missing {key}")
                    if gate == 'G10' and evidence.get('owner_decision') != 'APPROVED':
                        errors.append(f"{q.get('id')}: owner approval missing")
            if status == 'OWNER_APPROVED' and any(stages.get(g, {}).get('status') != 'COMPLETE' for g in GATES):
                errors.append(f"{q.get('id')}: owner-approved with incomplete gates")
    if active and active.get('id') != s.get('active_skill'):
        errors.append('active_skill does not match queue')
    return errors

def main():
    file = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('session.json')
    state = json.loads(file.read_text(encoding='utf-8'))
    errors = validate(state)
    if errors:
        print('\n'.join(errors))
        return 1
    active = next(q for q in state['queue'] if q['status'] == 'ACTIVE')
    next_gate = next((g for g in GATES if active.get('stages', {}).get(g, {}).get('status') != 'COMPLETE'), 'OWNER_REVIEW')
    print(f"QUEUE_OK active={active['id']} next_gate={next_gate} production=HOLD")
    print('Declaration validation only; no artistic/native approval.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
