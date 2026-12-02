# R3 monster art prompt log

The six prompt entries below summarize the executed ImageGen calls; they are not verbatim payloads. The original owner-provided reference files were used in every generation group. Hắc Giác Yêu Viên and Huyền Lân Xà were primary style references. Model version and cost were not reported. All new masters are unassigned art candidates; no gameplay mechanics were requested.

1. **Master sheet A:** four distinct full-body species in four transparent slots: jade-shell boar, iron-talon crane, ember-horn stag, frost-veil moth. Painterly Guofeng ink wash, semi-chibi, no scene or labels.
2. **Master sheet B:** reed-coil serpent, bronze-bell toad, ash-cinder ape and ink-bark turtle in a separate four-slot sheet. The ape silhouette was too close to the primary reference and was rejected after contact review.
3. **Targeted replacement:** standalone Cinder-Leaf Mantis to replace the ape concept. The initial transparent RGBA result was selected directly after alpha verification.
4. **Alpha edit attempt:** a follow-up edit of the mantis was superseded because it did not improve the already-transparent original.
5. **Animation sheet A:** four A species with SE/NE rows and idle/run/attack/hit/die poses.
6. **Animation sheet B:** four B species with the same requested layout and action poses.

## Production review

The eight isolated master cutouts have distinct, readable silhouettes and are preserved in `candidate_master_library.json` and `master_contact.png`. The animation source sheets were split and inspected. The contact review showed cross-cell clipping and several action poses too similar at 1x, so their extracted cels and atlas were deleted and **not** integrated. The original animation sheets and rejected contact sheet remain for provenance; `animation_source_qa.json` records the failure and cache key.
