# Appellate Division (all four departments): motion papers (notice of motion and memorandum of law)

Doc type `motion-brief` of court `nyappdiv` (folder: `courts/second-circuit/new-york/state/four-departments-of-the-appellate-division/`). Motion papers made on notice under 22 NYCRR 1250.4(a): a notice of motion followed by a memorandum of law in support. One self-contained folder:

| Path | What |
|---|---|
| `usage/FILED-EXAMPLE-motion-brief.pdf` | Notice of motion to intervene and memorandum of law, Third Department No. 533467, NYCLU (30 pp.) |
| `usage/FILED-EXAMPLE-motion-brief-2.pdf` | Memorandum of law in support of a stay pending appeal, Third Department No. CV-22-1955, Elias Law Group and Dreyer Boyajian (24 pp.) |
| `usage/FILED-EXAMPLE-motion-brief-3.pdf` | Notice of motion for a stay pending appeal with affirmation, First Department No. 2021-01099, Newman Ferrara (35 pp.) |
| `usage/SOURCE.md` | URL, case, docket, filer, dates filed and retrieved, SHA-256 of each exemplar |
| `usage/INPUT-motion-brief.md` | Transcription of exemplar 1 (the whole notice; an excerpt of the memorandum, see "Known gaps") |
| `usage/INPUT-motion-brief-4.md` | Fictional, structurally different sample: Fourth Department, 14-point, no tables, three caption sides, relief items, block quotations, footnotes, headings to level 4, two signers |
| `usage/OUTPUT-motion-brief.typst.pdf`, `usage/OUTPUT-motion-brief-4.typst.pdf` | `just render` of each INPUT |
| `typst/main.typ` | Entry point (reads the sample named by `--input sample=`) |
| `typst/nyappdiv-motion-brief.typ` | The template, `nyappdiv-motion-brief(meta, md)`. Patterns (headings, tables, footnotes, cross-engine line model) from this court's `reply-brief`; the layout of the papers from the motion exemplars |

Build (repository root, toolchain on PATH): `just render <this folder>`, then `just overlay <this folder>`.

## Governing rules

Verified 2026-12-15 against the Cornell LII reproductions (the official nycourts.gov pages were not reachable from the build host; see the court's `../rules.md` for the same limitation).

| Rule | Requirement | Where the template uses it | Source |
|---|---|---|---|
| 22 NYCRR 1250.4(a)(1) | Every motion is returnable at 10:00 a.m. on a Monday (or the first business day of the week) | Author's text: the return date is in the notice paragraph (`notice.paragraphs`) | https://www.law.cornell.edu/regulations/new-york/22-NYCRR-1250.4 |
| 22 NYCRR 1250.4(a)(2), (a)(4) | Motions on notice are filed at least one week before the return date with proof of service; notice as CPLR 2214(b), service as CPLR 2103 | The notice of motion is the first paper; the parties served are listed after the signature (`notice.to`, "TO:"). The proof of service itself is a separate paper (see "Known gaps") | same |
| 22 NYCRR 1250.4(a)(3) | Papers on a motion made before the appeal is decided include the order appealed from, the decision, and the notice of appeal with proof of filing | Not part of this template: they are exhibits to the supporting affirmation (see "Known gaps") | same |
| 22 NYCRR 1250.4(a)(8) | Oral argument of motions is not permitted | Nothing in the template requests argument (no argument notice on the caption, unlike a brief's cover) | same |
| 22 NYCRR 600.2(a)(3) (First Department) | The moving papers state the nature of the application, the return day, and the names, addresses and telephone numbers of the attorneys for all parties entitled to notice | `notice.paragraphs` (nature, return day), `notice.relief`, `notice.to` (addressees with address and telephone) | https://www.law.cornell.edu/regulations/new-york/22-NYCRR-600.2 |
| 22 NYCRR 850.4, 1000.4 (Third, Fourth Departments) | Procedure only: interim relief, pro hac vice, amicus leave (Third); digital submission conforming to Part 1245 Attachment A, proof of service of the notice of appeal (Fourth) | Nothing in the layout; the PDF is text-searchable with embedded fonts | https://www.law.cornell.edu/regulations/new-york/22-NYCRR-850.4 , https://www.law.cornell.edu/regulations/new-york/22-NYCRR-1000.4 |
| 22 NYCRR 1250.8 | Form of **briefs** (14-point, double spacing, one-inch margins, word limits, printing statement) | Not applied: 1250.8 governs briefs, and 1250.4 has no form rule for motion papers. See "Decision for David" | https://www.law.cornell.edu/regulations/new-york/22-NYCRR-1250.8 |

Not retrieved: CPLR 2101 (form of papers: paper size, legibility, minimum type size), which is the general form rule for papers in New York courts; law.justia.com served a bot challenge and nysenate.gov is JavaScript-only. 22 NYCRR 1245 Attachment A (NYSCEF technical requirements) was not found on LII. 22 NYCRR 202.5(a) (12-point minimum, one-inch margins) was read but governs papers in the trial courts, not the Appellate Division.

### What the rules leave open, and the template's choice (convention, tier 2)

| Choice | Template | Exemplars (filer) |
|---|---|---|
| Typeface | Times New Roman (house standard, docs/FONTS.md rule 6) | all three |
| Body size | 12-point; `type_size: 14` allowed | 12: NYCLU (1), Newman Ferrara (3); 14: Elias/Dreyer (2) |
| Spacing, margins, paper | double-spaced, one inch, letter | all three |
| Court heading | two bold lines at the left: "SUPREME COURT OF THE STATE OF NEW YORK" / "APPELLATE DIVISION: <DEPARTMENT>"; `court_align: center` centers them | left: 2, 3; centered: 1 |
| Caption | a box ruled top, right and bottom; designations toward the right; the docket number in a column at the right | box: 1, 3; no box: 2 |
| Title | bold, underlined, capitals, centered under the caption; on the memorandum also at the right of the caption | 1 (both), 3 (right); 2 (centered only) |
| Notice | double-spaced paragraphs; relief items single-spaced, indented, labelled (a), (b), (c); date and place at the left, signers at the right; "TO:" and the parties served | 1, 3 |
| Memorandum tables | table of contents and authorities after an unnumbered caption page, roman pages, argument from 1 (`tables: true`, default); or none, the argument under the caption (`tables: false`) | tables: 1; none: 2 |
| Headings | centered bold underlined capitals; points I., A., 1., a. | 1, 2, 3 |
| Footnotes | two points under the body | 1, 2 |

## Markdown contract

YAML frontmatter, then the memorandum as markdown (cmarker). Required keys: `department` ("First" … "Fourth"), `docket`, `caption`, `notice`, `memorandum_title`, `signature`.

| Key | Meaning |
|---|---|
| `department` | Printed as "APPELLATE DIVISION: <DEPARTMENT> DEPARTMENT" |
| `docket_label`, `docket`, `other_numbers` | The right-hand column of the caption (`docket_label` defaults to "Appellate Division Case No."); `other_numbers`: further lines (e.g. the County Clerk's index number) |
| `caption` | A list of sides: `names` (lines, inline markdown), `designation`, optional `joiner` (the word above the side; default "-against-") |
| `court_align` | `left` (default) or `center` |
| `type_size` | 12 (default) or 14 |
| `tables` | `true` (default): contents and authorities; `false`: none |
| `notice.title` | "Notice of Motion …" (printed in capitals) |
| `notice.paragraphs` | The notice's paragraphs (inline markdown; bold for "PLEASE TAKE NOTICE" if wanted) |
| `notice.relief` | Optional list of the orders sought, printed (a), (b), … |
| `notice.after` | Optional paragraphs after the relief ("PLEASE TAKE FURTHER NOTICE …") |
| `notice.signature` | Optional; the notice's own signature block (defaults to `signature`) |
| `notice.to` | List of addressees, each a list of lines |
| `memorandum_title` | The memorandum's title |
| `signature` | `date`, optional `place`, optional `closing`, `blocks` (each: optional `sign` (e.g. "/s/ Name", underlined), `firm`, optional `by`, `names`, `lines`), optional `attorneys_for` |
| `authorities` | Keys used by `[text](toa:key)` links in the body: `kind` (case, constitution, statute, regulation, rule, other), `name` (cases), `cite`, optional `sort` |

Body: `#` section headings (Preliminary Statement, Argument, Conclusion …), `##` points (I.), `###` (A.), `####` (1.); block quotations with `>`; footnotes `[^x]`. With `tables: true`, paragraphs before the first heading are set under the title on the caption page.

## Decision for David

The court's `../rules.md` (NYAPPDIV-MOT-004, kind C) says that where motion papers are a memorandum of law, the brief rules of 1250.8 (14-point) apply. 1250.8's text governs briefs, and 1250.4 has no form rule; two of the three filers set their memoranda in 12-point and one in 14. The template therefore defaults to 12-point and accepts `type_size: 14`. If the court requires 14-point memoranda, change `default-size` (one line) and `allowed-sizes`.

## Known gaps

1. **Official render.** The committed OUTPUTs were rendered with the pinned Times New Roman 2.82 files (sha256 matching data/render-pin.json); `pdffonts` shows only embedded Times New Roman subsets.
2. **Sample 1 is an excerpt.** The memorandum is transcribed in part (listed in `usage/SOURCE.md`); its footnotes are renumbered 1-3 (the filed ones are 6-8). The notice's text is in the frontmatter, so Gate 0 (which reads the markdown body) checks the memorandum's text, not the notice's.
3. **Supporting affirmation, exhibits and proof of service** (1250.4(a)(2), (a)(3)) are separate papers and are not produced by this template.
4. **Statement of Facts sub-headings** are numbered I., II. like points; exemplar 1 sets them as unnumbered bold capitals (tier 3, accepted).
5. **Signature**: "By:" precedes the signer's name; exemplar 1 prints "by" in lower case (tier 3).
6. **latex and docx engines** are not delivered for this doc type (the unit asks for typst).
