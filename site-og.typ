// Site OG variant 1 — Terminal
// Axis: devtools / shell self-introduction. The homepage as a tiny session.

#set page(width: 1200pt, height: 630pt, margin: 0pt, fill: rgb("#101010"))
#set text(font: "Iosevka NF", fill: rgb("#ededed"), size: 24pt)

// top status line
#place(top + left, dx: 64pt, dy: 56pt)[
  #text(size: 23pt, fill: rgb("#9c9c9c"))[himanshu.co]
]
#place(top + right, dx: -64pt, dy: 58pt)[
  #text(size: 21pt, fill: rgb("#6b6b6b"))[~]
]

// whoami
#place(top + left, dx: 64pt, dy: 146pt)[
  #text(size: 25pt, fill: rgb("#6b6b6b"))[>] #h(10pt) #text(size: 25pt, fill: rgb("#9c9c9c"))[whoami]
]
#place(top + left, dx: 64pt, dy: 190pt)[
  #text(size: 78pt, weight: 400, fill: rgb("#ededed"), tracking: -0.5pt)[Himanshu Sardana]
]

// bio block
#place(top + left, dx: 64pt, dy: 326pt)[
  #text(size: 25pt, fill: rgb("#6b6b6b"))[>] #h(10pt) #text(size: 25pt, fill: rgb("#9c9c9c"))[cat about.txt]
]
#place(top + left, dx: 64pt, dy: 372pt, block(width: 1010pt)[
  #set par(leading: 0.72em, justify: false)
  #text(size: 27pt, fill: rgb("#c9c9c9"))[I build fast tools for the terminal and the web: TUIs, static site generators, devtools and systems projects.]
])

// bottom hairline + metadata
#place(top + left, dx: 64pt, dy: 516pt, rect(width: 1072pt, height: 1pt, fill: rgb("#262626")))
#place(top + left, dx: 64pt, dy: 548pt)[
  #text(size: 22pt, fill: rgb("#9c9c9c"))[github.com/HimanshuSardana]
]
#place(top + right, dx: -64pt, dy: 550pt)[
  #text(size: 21pt, fill: rgb("#6b6b6b"))[Go · Python · TypeScript]
]
