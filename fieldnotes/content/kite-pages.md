---
title: Pages in kite
date: 2026-12-27
tags: [kite, ssg]
home: false
---

I added a `new-page` command to kite, my static site generator, so a section like
this one can live in its own directory:

```sh
kite new-page fieldnotes
```

That scaffolds `fieldnotes/index.html` and a `fieldnotes/content/` directory.
Markdown files in `content/` render under `/fieldnotes/<slug>/` with the site's
normal post layout, while `index.html` gets the section's post list as
`.Posts`. Posts still join the home feed, tags, sitemap and social cards.

This page is the first one built with it.
