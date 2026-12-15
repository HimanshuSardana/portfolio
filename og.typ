// Open graph card for himanshu.co posts.
// Rendered by `kite build` into output/<slug>/og.png.
// Post data arrives as `--input` values, readable via sys.inputs.

#set page(width: 1200pt, height: 630pt, margin: 0pt, fill: rgb("#101010"))
#set text(font: "Iosevka NF", fill: rgb("#ededed"), size: 24pt)

#let title = sys.inputs.at("title", default: "")
#let author = sys.inputs.at("author", default: "")
#let date = sys.inputs.at("date", default: "")
#let tags = sys.inputs.at("tags", default: "")
#let slug = sys.inputs.at("slug", default: "")
#let url = sys.inputs.at("url", default: "")
#let host = if url != "" { url.replace("https://", "").replace("http://", "").split("/").at(0) } else { "himanshu.co" }

#let tsize = if title.len() <= 14 { 104pt } else if title.len() <= 28 { 76pt } else if title.len() <= 50 { 62pt } else { 48pt }
#let meta = (date, tags).filter(s => s != "").join("  ·  ")

// top status line
#place(top + left, dx: 64pt, dy: 56pt)[
  #text(size: 23pt, fill: rgb("#9c9c9c"))[#host]
]
#place(top + right, dx: -64pt, dy: 58pt)[
  #text(size: 21pt, fill: rgb("#6b6b6b"))[writing]
]

// prompt + path
#place(top + left, dx: 64pt, dy: 168pt)[
  #text(size: 26pt, fill: rgb("#6b6b6b"))[>] #h(10pt) #text(size: 26pt, fill: rgb("#9c9c9c"))[~/writing/#(slug + ".md")]
]

// title
#place(top + left, dx: 64pt, dy: 232pt, block(width: 1072pt)[
  #set par(leading: 0.72em, justify: false)
  #text(size: tsize, weight: 400, fill: rgb("#ededed"), tracking: -0.5pt)[#title]
])

// bottom hairline + metadata
#place(top + left, dx: 64pt, dy: 516pt, rect(width: 1072pt, height: 1pt, fill: rgb("#262626")))
#place(top + left, dx: 64pt, dy: 548pt)[
  #text(size: 24pt, fill: rgb("#9c9c9c"))[#author]
]
#place(top + right, dx: -64pt, dy: 550pt)[
  #text(size: 22pt, fill: rgb("#6b6b6b"))[#meta]
]
