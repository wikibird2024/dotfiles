---
name: team-spec
description: Check the team's live spec on Google Docs (AR Coating Restoration line) for changes and report what they mean for this project. Use at the start of work in an AR Coating Restoration machine project (cooling, spray, plasma, heat drying, conveyor...), and whenever the spec, a spec change or "check the spec" comes up. Read only, apart from the project's memory.
---

# Team spec on Google Docs

Projects of the AR Coating Restoration line get their spec straight from the
team's Google Doc, not from a downloaded docx. Hao Tran decided this on
2026-12-03.

- Doc: "1.1 AR Coating Restoration Specification V12", ID
  `1UoPQoChPmMpHHp8Gd1v-IXVNFwdwFYg2aRadrat8EB8`, in Drive folder
  "3. AR Coating Restoration/Specification" (`13WwUu27XVrTmd3AYScqHokuZ516_Tm_j`).
  If it's gone or renamed (a V13), search that folder with the Google Drive connector.
- Read it with the Google Drive / Google Docs connector. No download, no zip+XML extraction.

## Steps

1. **Check first.** Compare the doc's `modifiedTime` with the last-seen time in
   the project's memory. If it's unchanged, say so in one line and stop.
2. **If it changed,** read only this project's sections (listed in the
   project's memory; if they aren't there yet, find them from the table of
   contents and save them).
3. **Report** what changed in those sections and what it affects in the code
   (commands, I/O, requirements). Figures count too: say when a figure the
   project uses was replaced.
4. **Update the project's memory:** the change summary and the new last-seen time.

Protocol, requirement and code changes still need Hao's yes first: the spec
belongs to the team.
