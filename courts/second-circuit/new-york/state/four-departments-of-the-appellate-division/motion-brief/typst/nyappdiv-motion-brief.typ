// New York Supreme Court, Appellate Division (any of the four departments): motion papers made on notice,
// that is a notice of motion (22 NYCRR 1250.4(a)) followed by a memorandum of law in support.
//
// Rule-driven and content-agnostic. Rule references are in ../README.md ("Governing rules"). No case-specific
// text, no coordinates measured off any filed paper, no forced line breaks. The memorandum is the markdown body
// (rendered by cmarker); the notice of motion, the caption and the signature come from the YAML frontmatter of the
// same file (schema: ../README.md, "Markdown contract").
//
// Part 1250 sets no typeface, size, spacing or margin for motion papers (1250.4 has none; its form rules, 1250.8,
// govern briefs). The numbers below follow the papers filed in this court by different filers (../usage/SOURCE.md):
// Times New Roman, 12-point body (14-point if the frontmatter asks: `type_size`), double-spaced, one-inch margins,
// letter paper. Each is marked "convention" where it is set.
//
// Cross-engine layout model (lib/typst/xengine.typ): every line is a box of its pitch with the baseline at 0.8 of
// it, the boxes touch, and the space between blocks is the larger of the space below the one and above the other.

#import "@preview/cmarker:0.1.10"
#import "/lib/typst/xengine.typ": xengine, edges, listing-row

// ---------------------------------------------------------------------------
// Parameters (the only numbers in this file; each traces to a rule or a convention)
// ---------------------------------------------------------------------------

#let font-family = ("Times New Roman", "Liberation Serif")   // convention: all three filed papers are Times New Roman; vendored in /fonts
#let default-size = 12                     // convention: the body size of two of the three filers (the third uses 14; `type_size`)
#let allowed-sizes = (12, 14)
#let page-margin = 1in                     // convention: one inch on all sides in every filed paper
#let footer-distance = 0.5in               // the page number's line box ends half an inch above the page edge
#let para-indent = 0.5in
#let heading-tab = 0.5in                   // a heading label in a half-inch box, its text hanging after it
#let toc-depth = 4
#let toc-col = 0.5in                       // contents: the page column the rows wrap before
#let toa-col = 1in                         // authorities: the page column ("9, 12" and "passim" fit)
#let toa-hang = 0.5in                      // an authority's later lines hang this far in
#let lead-slack = 4pt
#let passim-threshold = 7                  // an authority cited on this many pages or more prints "passim"
#let caption-col = 4.25in                  // the caption box at the left; the docket (and title) column at the right
#let caption-gutter = 0.3in
#let caption-pad = 6pt                     // inside the caption box, off its rules
#let designation-left = 2.25in             // a party's designation, toward the right of the caption box
#let relief-indent = 0.5in                 // the relief items of a notice: indented and hanging after their label
#let to-col = 0.6in                        // "TO:" and the addressees after it
#let sig-left = 3.25in                     // the signature block in the right half of the line

// ---------------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------------

#let unloose(body) = {
  if body.func() != [].func() { return body }
  let cs = body.children
  while cs.len() > 0 and cs.last().func() in (parbreak, [ ].func()) { cs = cs.slice(0, -1) }
  while cs.len() > 0 and cs.first().func() in (parbreak, [ ].func()) { cs = cs.slice(1) }
  cs.join()
}

/// Render an inline markdown string (italics, bold) as inline content.
#let inl(s) = unloose(cmarker.render(s, raw-typst: false, smart-punctuation: true))

#let plain(c) = {
  if type(c) == str { c }
  else if c == [] { "" }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(plain).join() }
  else if c.has("body") { plain(c.body) }
  else if c.func() == [ ].func() { " " }
  else { "" }
}

#let need(meta, key, what: "metadata") = {
  if key not in meta { panic("nyappdiv-motion-brief: missing required " + what + " field `" + key + "`") }
  meta.at(key)
}

/// Split "---\nyaml\n---\nbody" into (meta, body).
#let split-frontmatter(src) = {
  let m = src.match(regex("^---\r?\n([\\s\\S]*?)\r?\n---[ \t]*\r?\n"))
  if m == none { panic("nyappdiv-motion-brief: the sample must start with a YAML frontmatter block") }
  (yaml(bytes(m.captures.at(0))), src.slice(m.end))
}

/// Put an invisible `tag` right after the first word of `c` (see the reply-brief template of this court for why).
#let tag-after-first-word(c, tag) = {
  if type(c) == str or c.func() == text {
    let t = if type(c) == str { c } else { c.text }
    let m = t.match(regex("^\\s*\\S+"))
    if m == none { return (c, false) }
    return ([#m.text#tag#t.slice(m.end)], true)
  }
  if c.func() == emph { let r = tag-after-first-word(c.body, tag); return (emph(r.first()), r.last()) }
  if c.func() == strong { let r = tag-after-first-word(c.body, tag); return (strong(r.first()), r.last()) }
  if c.func() == [].func() {
    let out = ()
    let placed = false
    for ch in c.children {
      if placed { out.push(ch) }
      else { let r = tag-after-first-word(ch, tag); out.push(r.first()); placed = r.last() }
    }
    return (out.join(), placed)
  }
  (c, false)
}

/// The printed page number at `loc`, or none on an unnumbered page (the memorandum's caption page).
/// An underline under the baseline (the line-box model moves typst's default position into the letters).
#let ul(body) = underline(offset: 0.18em, stroke: 0.05em, evade: true, body)

#let page-label(loc) = { let n = loc.page-numbering(); if n == none { none } else { numbering(n, ..counter(page).at(loc)) } }

// ---------------------------------------------------------------------------
// The paper
// ---------------------------------------------------------------------------

#let nyappdiv-motion-brief(meta, md) = {
  for k in ("department", "docket", "caption", "notice", "memorandum_title", "signature") { let _ = need(meta, k) }
  let size = meta.at("type_size", default: default-size)
  if size not in allowed-sizes {
    panic("nyappdiv-motion-brief: `type_size` must be one of " + allowed-sizes.map(str).join(", "))
  }
  let type-size = size * 1pt
  let note-size = type-size - 2pt               // convention: the filers' footnotes are two points under the body
  let pitch-body = 2 * type-size                // double-spaced text (convention; every filed paper)
  let pitch-single = 1.15 * type-size           // single lines: caption, headings, quotations, tables, signature
  let pitch-note = 1.15 * note-size
  let blank = pitch-single
  let heading-above = pitch-single
  let heading-below = 0.75 * pitch-single
  let sub-above = 0.75 * pitch-single
  let sub-below = 0.4 * pitch-single
  let quote-gap = 0.9 * pitch-single
  let gap = 0.6 * pitch-single                   // between the parts of the caption and the signature
  let authorities = meta.at("authorities", default: (:))
  let tables = meta.at("tables", default: true)

  // ---- single-spaced lines; "" is a blank line ----
  let line-stack(items, above: 0pt, inset-l: 0pt, align-to: left) = {
    set text(..edges(pitch-single))
    set par(first-line-indent: 0pt, hanging-indent: 0pt)
    let g = above
    for i in items {
      if i == "" { g += blank } else {
        block(width: 100%, above: g, below: 0pt, pad(left: inset-l, align(align-to, i)))
        g = 0pt
      }
    }
  }

  // ---- heading label: I. / A. / 1. / a. (levels 2 to 5) ----
  let heading-label(h) = {
    let n = counter(heading).at(h.location()).at(h.level - 1, default: 1)
    if h.level < 2 or h.level > 5 { panic("nyappdiv-motion-brief: headings deeper than level 5 are not supported") }
    numbering(("I.", "A.", "1.", "a.").at(h.level - 2), n)
  }

  // ---- the court, the caption box and the right-hand column (title, docket) ----
  let court-lines = (
    strong[SUPREME COURT OF THE STATE OF NEW YORK],
    strong[APPELLATE DIVISION: #upper(need(meta, "department")) DEPARTMENT],
  )
  let docket-lines = {
    let l = (inl(meta.at("docket_label", default: "Appellate Division Case No.")), inl(need(meta, "docket")))
    for x in meta.at("other_numbers", default: ()) { l.push(""); l.push(inl(x)) }
    l
  }
  let caption-box = {
    let cap = ()
    for (i, side) in need(meta, "caption").enumerate() {
      if i > 0 {
        cap.push("")
        cap.push(pad(left: para-indent, inl(side.at("joiner", default: "-against-"))))
        cap.push("")
      }
      cap += side.names.map(inl)
      cap.push("")
      cap.push(pad(left: designation-left, inl(need(side, "designation", what: "caption side"))))
    }
    block(width: 100%, inset: (top: caption-pad, right: caption-pad, bottom: caption-pad),
      stroke: (top: 0.75pt, right: 0.75pt, bottom: 0.75pt), line-stack(cap))
  }
  let caption(title-right) = {
    // convention: two of the three filers set the court at the left (court_align: center for the third's style)
    line-stack(court-lines, align-to: if meta.at("court_align", default: "left") == "center" { center } else { left })
    let right = ()
    if title-right != none { right.push(strong(ul(upper(title-right)))); right.push("") }
    right += docket-lines
    block(width: 100%, above: gap, below: 0pt, breakable: false, grid(
      columns: (caption-col, caption-gutter, 1fr), align: (top, top, horizon),
      caption-box, [], line-stack(right)))
  }
  let title(t) = block(width: 100%, above: gap + blank, below: gap, sticky: true, breakable: false, {
    set text(..edges(pitch-single))
    set par(first-line-indent: 0pt)
    align(center, strong(ul(upper(inl(t)))))
  })

  // ---- signature: the date and place at the left, the signers in the right half ----
  let signature(sig) = {
    let left-lines = (inl(need(sig, "date", what: "signature")),)
    if "place" in sig { left-lines.push(inl(sig.place)) }
    let right = ()
    if "closing" in sig { right.push(inl(sig.closing)); right.push("") }
    for (i, b) in need(sig, "blocks", what: "signature").enumerate() {
      if i > 0 { right.push("") }
      if "sign" in b { right.push(ul(inl(b.sign))) }
      right.push(upper(inl(b.firm)))
      if "by" in b { right.push([By: #inl(b.by)]) }
      right += b.at("names", default: ()).map(inl)
      right += b.at("lines", default: ()).map(inl)
    }
    if "attorneys_for" in sig { right.push(""); right.push(emph(inl(sig.attorneys_for))) }
    block(width: 100%, above: heading-above, below: 0pt, breakable: false, {
      line-stack(left-lines)
      line-stack(right, above: gap, inset-l: sig-left)
    })
  }

  // ---- document-wide settings ----
  set document(title: plain(inl(need(meta.notice, "title", what: "notice"))) + ", " + str(need(meta, "docket")),
    author: plain(inl(meta.signature.blocks.first().firm)))
  set page(paper: "us-letter", margin: page-margin, numbering: "1",
    footer-descent: page-margin - footer-distance - pitch-single,
    footer: context {
      let n = here().page-numbering()
      if n != none { align(center, text(..edges(pitch-single), counter(page).display(n))) }
    })
  set text(font: font-family, size: type-size, lang: "en", region: "us", fallback: false)
  set par(first-line-indent: (amount: para-indent, all: true))
  show: xengine.with(pitch: pitch-body)
  set heading(numbering: none)
  set footnote.entry(gap: 0.4 * pitch-note, clearance: pitch-single, indent: 0pt,
    separator: line(length: 2in, stroke: 0.5pt))
  show footnote.entry: it => {
    let note = it.note
    let num = numbering(note.numbering, ..counter(footnote).at(note.location()))
    set text(size: note-size, ..edges(pitch-note))
    set par(first-line-indent: 0pt, hanging-indent: 0pt, leading: 0pt, spacing: 0pt)
    [#super(num) #note.body]
  }
  // Block quotations: single-spaced and indented half an inch on both sides.
  show quote.where(block: true): it => block(width: 100%, above: quote-gap, below: quote-gap, {
    set text(..edges(pitch-single))
    set par(first-line-indent: 0pt, spacing: quote-gap)
    pad(left: para-indent, right: para-indent, it.body)
  })
  show heading: it => {
    set text(size: type-size, ..edges(pitch-single))
    set par(first-line-indent: 0pt, hanging-indent: 0pt)
    if it.level == 1 or it.numbering == none {
      block(width: 100%, sticky: true, breakable: false, above: heading-above, below: heading-below,
        align(center, strong(ul(upper(it.body)))))
    } else {
      let ind = (it.level - 2) * heading-tab
      let lab = heading-label(it)
      block(width: 100%, sticky: true, breakable: false, above: sub-above, below: sub-below,
        pad(left: ind, par(hanging-indent: heading-tab, {
          box(width: heading-tab, strong(lab))
          if it.level == 2 { strong(upper(it.body)) }
          else if it.level >= 4 { strong(emph(it.body)) }
          else { strong(it.body) }
        })))
    }
  }
  show link: it => {
    if type(it.dest) == str and it.dest.starts-with("toa:") {
      tag-after-first-word(it.body, [#metadata(it.dest.slice(4))<toa-hit>]).first()
    } else { it.body }
  }

  // =========================================================================
  // 1. Notice of motion (1250.4(a)): its own pages, numbered from 1.
  // =========================================================================
  let notice = meta.notice
  counter(page).update(1)
  caption(none)
  title(need(notice, "title", what: "notice"))
  for p in need(notice, "paragraphs", what: "notice") { par(inl(p)) }
  let relief = notice.at("relief", default: ())
  for (i, r) in relief.enumerate() {
    block(width: 100%, above: if i == 0 { quote-gap } else { gap }, below: if i == relief.len() - 1 { quote-gap } else { 0pt }, {
      set text(..edges(pitch-single))
      set par(first-line-indent: 0pt, hanging-indent: relief-indent)
      pad(left: relief-indent, right: relief-indent, par[#box(width: relief-indent, numbering("(a)", i + 1))#inl(r)])
    })
  }
  for p in notice.at("after", default: ()) { par(inl(p)) }
  signature(notice.at("signature", default: meta.signature))
  // The parties served (CPLR 2214(b) notice): "TO:" and each addressee's lines.
  let to = notice.at("to", default: ())
  if to.len() > 0 {
    block(width: 100%, above: heading-above, below: 0pt, grid(columns: (to-col, 1fr), {
        set text(..edges(pitch-single)); [TO:]
      }, {
        // each addressee stays on one page
        for (i, a) in to.enumerate() {
          block(width: 100%, above: if i > 0 { blank } else { 0pt }, below: 0pt, breakable: false, line-stack(a.map(inl)))
        }
      }))
  }

  // =========================================================================
  // 2. Memorandum of law: the caption again, with the title at the right and under the box.
  //    With `tables` (the default): contents and authorities on roman pages, the argument from 1.
  // =========================================================================
  // Paragraphs placed under the title before the tables (an introduction on the caption page).
  let parts = md.trim(at: end).split(regex("\n[ \t]*\n"))
  let render(s) = cmarker.render(s, raw-typst: false, smart-punctuation: true, h1-level: 1)
  let mtitle = inl(need(meta, "memorandum_title"))
  if tables {
    // The caption page is unnumbered: the tables follow on roman pages, the argument from 1.
    set page(numbering: none)
    caption(mtitle)
    title(meta.memorandum_title)
    let intro = ()
    while parts.len() > 0 and not parts.first().starts-with("#") { intro.push(parts.remove(0)) }
    if intro.len() > 0 { render(intro.join("\n\n")) }
  } else {
    pagebreak()
    counter(page).update(1)
    caption(mtitle)
    title(meta.memorandum_title)
  }
  if tables {
    set page(numbering: "i")
    counter(page).update(1)
    // ---- table of contents ----
    heading(level: 1, numbering: none, outlined: false)[Table of Contents]
    block(width: 100%, above: 0pt, below: 0pt, sticky: true, {
      set text(..edges(pitch-single))
      align(right, strong(ul[Page]))
    })
    context {
      set text(..edges(pitch-single))
      for hd in query(heading.where(outlined: true)) {
        if hd.level > toc-depth { continue }
        let loc = hd.location()
        let numbered = hd.numbering != none and hd.level >= 2
        let row = if not numbered { (upper(hd.body), heading-tab, 0.4 * pitch-single) } else {
          let ind = (hd.level - 2) * heading-tab
          let t = if hd.level == 2 { upper(hd.body) } else { hd.body }
          ([#h(ind)#box(width: heading-tab, heading-label(hd))#t], ind + heading-tab, 0pt)
        }
        listing-row(loc, [#row.at(0)#h(lead-slack)], page-label(loc), toc-col, row.at(1), row.at(2))
      }
    }
    // ---- table of authorities (from the `toa:` links of the body) ----
    let groups = (("case", "Cases"), ("constitution", "Constitutional Provisions"), ("statute", "Statutes"),
      ("regulation", "Regulations"), ("rule", "Rules"), ("other", "Other Authorities"))
    pagebreak()
    heading(level: 1, numbering: none, outlined: false)[Table of Authorities]
    context {
      set text(..edges(pitch-single))
      set par(first-line-indent: 0pt)
      let hits = query(<toa-hit>)
      for h in hits {
        if h.value not in authorities {
          panic("nyappdiv-motion-brief: link `toa:" + h.value + "` has no entry under `authorities:` in the frontmatter")
        }
      }
      let sort-key(a) = lower(plain(inl(a.at("sort", default: a.at("name", default: "") + " " + a.cite))))
        .replace(regex("[^a-z0-9 ]"), "")
      let first = true
      for (kind, gtitle) in groups {
        let members = authorities.pairs()
          .filter(p => p.last().kind == kind and hits.any(h => h.value == p.first()))
          .sorted(key: p => sort-key(p.last()))
        if members.len() == 0 { continue }
        block(width: 100%, above: if first { 0pt } else { heading-above }, below: 0.3 * pitch-single, sticky: true, {
          strong(gtitle)
          if first { h(1fr); strong(ul[Page(s)]) }
        })
        first = false
        for (key, a) in members {
          let pages = ()
          for h in hits.filter(h => h.value == key) {
            let label = page-label(h.location())
            if label != none and label not in pages { pages.push(label) }
          }
          let page-text = if pages.len() >= passim-threshold { emph[passim] } else { pages.join(", ") }
          let entry = if "name" in a {
            [#if kind == "case" { emph(inl(a.name)) } else { inl(a.name) }, #inl(a.cite)]
          } else { inl(a.cite) }
          listing-row(none, [#entry#h(lead-slack)], page-text, toa-col, toa-hang, 0.3 * pitch-single)
        }
      }
    }
  }
  // The argument: arabic from 1 (the page settings of the tables above end with their scope, on a new page).
  if tables { counter(page).update(1) }
  {
    set heading(numbering: "1")
    // The signature never stands alone on a page: the memorandum's last paragraph (and a heading just before it)
    // is kept with it. Footnote definitions are not paragraphs of the text and take no part.
    let k = parts.len() - 1
    while k > 0 and parts.at(k).starts-with("[^") { k -= 1 }
    let first = if k > 0 and parts.at(k - 1).starts-with("#") { k - 1 } else { k }
    let notes = parts.slice(k + 1)
    let head = parts.slice(0, first) + notes
    let tail = parts.slice(first, k + 1)
    if parts.len() == 0 or tail.len() == 0 or tail.first().starts-with("[^") {
      render(parts.join("\n\n"))
      signature(meta.signature)
    } else {
      render(head.join("\n\n"))
      block(width: 100%, breakable: false, above: if tail.first().starts-with("#") { heading-above } else { 0pt },
        below: 0pt, { render(tail.join("\n\n")); signature(meta.signature) })
    }
  }
}
