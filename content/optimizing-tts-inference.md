---
title: Optimizing On-Device TTS Inference
date: 2026-12-21T15:18:34+05:30
tags: [local ai]
---

I've been working on [nightstand](https://github.com/himanshusardana/nightstand)
lately, its a self-hostable ebook reader that syncs reading progress across devices.

I usually read books and manga on my phone while travelling and on my tablet when in my
room, its quite a hassle to switch between the two since I don't remember which chapter
I left off at, Admittedly not a big problem but irritating enough that I wanted
something to solve it.

Another feature that I can't live without is narration, the app I used to use before had
it and it was a life-saver, it narrates the text and highlights each word as it says it.
Its especially useful in winters when I don't want to get my hands out from under the
blanket to scroll to the next page :p

## Options for TTS
The most convenient option was to use the phone's inbuilt TTS engine. Which is what the
app I used to read books earlier had, and while it works fine, it sounds a bit robotic
(and I couldn't see myself listening to it for hours at a time), since I was making my
own app, I wanted to try my hand at seeing if I could mimic an audiobook-like feeling
using a small TTS model, I kept my expectations low but the end result was actually
really good.

## Testing Models
I am knowledgeable about local LLMs but not so much about TTS models, I consulted my
good friends ChatGPT and Reddit and ended up trying 3 different models.

My requirements for the model were:

- Should not sound (too) robotic
- Inference should be near-realtime (I didn't want the narrator to stop after every 1-2
  sentences)

I tested each of the models using Dr. Hiriluk's quote:

> When do you think people die? When they are shot through the heart by the bullet of a pistol? No. When they are ravaged by an incurable disease? No. When they drink a soup made from a poisonous mushroom!? No! It’s when… they are forgotten.

### Supersonic 3
This was the largest model by far (99M parameters) and while it sounded good enough, on
my phone, it was not near-realtime, often taking upto 2-3s to synthesize one sentence.

```audio
/audio/supertonic3.mp3
```

### Phonon 31M
This model hit the sweet spot, it was just fast enough to where small optimizations
(discussed below) got it to a point where there was almost zero **perceived latency**
while also sounding somewhat human. (Although the intonation could probably use some
work, but i'm not complaning)

```audio
/audio/phonon-31m.mp3
```

### Piper-Lessac
This model was the smallest (16M parameters) and was extremely quick, but the voice
quality was kinda *meh* and sounded too \*robotic\*
```audio
/audio/piper-lessac.mp3
```

My opinions might change as I try more models in the future but as of writing this post,
my TTS model of choice is **Phonon 31M**

## Benchmarks
Since I wanted **Phonon** to run on-device, I wanted exact numbers to see if my
"optimizations" actually worked and had any considerable change, I tested it across 3
different lines.

| type | audio | wall | TTFA | realtime |
| --- | ---: | ---: | ---: | ---: |
| **short** | 3.04s | 0.90s | 83ms | 3.4x |
| **medium** | 8.96s | 2.01s | 118ms | 4.5x |
| **long** | 24.0s | 5.13s | 94ms | 4.7x |

Meaning for short sentences, my app would wait 3.04s after I clicked the play button
before actually playing the speech output. For longer sentences, this went all the way
up to 24s.

## Optimizing
My initial experience with running the models on-device was terrible, there were
frequent pauses when one sentence ended and another one began. There was also a considerable
gap between when I pressed the play button and when the narration actually started, this
led me to see where the bottleneck was since the models all advertised sub-second times.

### Streaming
The first and glaring issue was the way in which I was playing the audio, I split the
text into sentences, passed the first sentence to the model and waited for it to
synthesize speech for the entire sentence, and only then would I begin playing the audio.

This was the wrong approach, since similar to LLMs, TTS models too support streaming
(output the result in chunks instead of all at once), meaning that I could begin
streaming as soon as the first audio chunk became available instead of waiting for the
entire sentence to be done synthesizing. This is what the model cards referred to as
**TTFA (Time to First Audio)**

```kotlin
val track = createStreamingTrack(sampleRate = 24000) // MODE_STREAM
track.play()

engine.speak(clean) { pcm -> // callback fires as frames are generated
    track.write(toShortPcm(pcm), 0, pcm.size)
    samplesWritten.addAndGet(pcm.size.toLong())
    !cancelled.get() // return false to stop early
}
```

```tikz
\usetikzlibrary{positioning,calc}
\begin{tikzpicture}[
  scale=1.45,
  transform shape,
  font=\footnotesize,
  x=0.8cm,
  y=1.05cm,
  synth/.style={draw=blue!55!black, fill=blue!16, rounded corners=1.5pt},
  play/.style={draw=orange!70!black, fill=orange!22, rounded corners=1.5pt},
  rowlabel/.style={anchor=east, font=\footnotesize, text=black!80},
  group/.style={anchor=west, font=\small\bfseries},
  axis/.style={->, thin, black!55}
]
% legend
\filldraw[synth] (7.6,2.0) rectangle (8.05,2.28);
\node[anchor=west, font=\scriptsize, text=black!75] at (8.15,2.14) {synthesis};
\filldraw[play] (9.9,2.0) rectangle (10.35,2.28);
\node[anchor=west, font=\scriptsize, text=black!75] at (10.45,2.14) {playback};

% without streaming
\node[group] at (-0.25,2.0) {Without streaming};
\node[rowlabel] at (-0.25,1.35) {synth};
\filldraw[synth] (0,1.18) rectangle (3,1.52);
\node[rowlabel] at (-0.25,0.60) {play};
\filldraw[play] (3,0.43) rectangle (8,0.77);

% with streaming
\node[group] at (-0.25,-1.70) {With streaming};
\node[rowlabel] at (-0.25,-2.30) {synth};
\filldraw[synth] (0,-2.47) rectangle (3,-2.13);
\node[rowlabel] at (-0.25,-3.05) {play};
\filldraw[play] (1,-3.22) rectangle (6,-2.88);

% TTFA: playback starts on first audio chunk
\draw[<->, thin, red!65!black] (0,-2.68) -- (1,-2.68);
\node[anchor=west, font=\scriptsize, text=red!65!black] at (1.1,-2.68) {TTFA};

% timeline
\draw[axis] (0,-3.65) -- (12.4,-3.65);
\foreach \t in {0,...,12} {
  \draw[black!45, thin] (\t,-3.65) -- (\t,-3.75);
  \node[anchor=north, font=\scriptsize, text=black!65] at (\t,-3.8) {\t};
}
\node[anchor=north, font=\scriptsize, text=black!65] at (6,-4.1) {time (s)};
\end{tikzpicture}
```

### Prefetching Sentences
With the major issue solved, I moved my attention to the second issue, small gaps
between when one sentence ended and the next one began.

This was occuring because as soon as the first sentence ended, only then would I send
the second sentence to the model, for which I'd have to wait an addition **TTFA** units
of time before I could hear its output.

I solved this by **pre-fetching**, sending sentence $N+1$ to the model while the audio
for sentence $N$ was still streaming. This cut down the inter-sentence gap to almost zero.

```kotlin
// sentence N: stream now; when synthesis finishes, start N+1 in background
speakPhononStreaming(model, item, sentenceStart, sentenceText) {
    if (prefetchHolder[0] == null && next != null) {
        prefetchHolder[0] = PrefetchedSentence(
            audio = async(Dispatchers.IO) { synthesize(model, next.text) } // N+1
        )
    }
}

// sentence N+1: already ready -> play immediately
val audio = prefetched.await()
speakNeuralAudio(audio, nextItem, nextStart, nextText, playbackRate)
```

```tikz
\usetikzlibrary{positioning,calc}
\begin{tikzpicture}[
  scale=1.45,
  transform shape,
  font=\footnotesize,
  x=0.8cm,
  y=1.05cm,
  synth/.style={draw=blue!55!black, fill=blue!16, rounded corners=1.5pt},
  play/.style={draw=orange!70!black, fill=orange!22, rounded corners=1.5pt},
  rowlabel/.style={anchor=east, font=\footnotesize, text=black!80},
  group/.style={anchor=west, font=\small\bfseries},
  axis/.style={->, thin, black!55}
]
% legend
\filldraw[synth] (7.6,2.0) rectangle (8.05,2.28);
\node[anchor=west, font=\scriptsize, text=black!75] at (8.15,2.14) {synthesis};
\filldraw[play] (9.9,2.0) rectangle (10.35,2.28);
\node[anchor=west, font=\scriptsize, text=black!75] at (10.45,2.14) {playback};

% without prefetching
\node[group] at (-0.25,2.0) {Without prefetching};
\node[rowlabel] at (-0.25,1.35) {synth 1};
\filldraw[synth] (0,1.18) rectangle (3,1.52);
\node[rowlabel] at (-0.25,0.60) {play 1};
\filldraw[play] (1,0.43) rectangle (6,0.77);
\node[rowlabel] at (-0.25,-0.15) {synth 2};
\filldraw[synth] (6,-0.32) rectangle (9,0.02);
\node[rowlabel] at (-0.25,-0.90) {play 2};
\filldraw[play] (7,-1.07) rectangle (12,-0.73);

% TTFA gap between sentence 1 playback and sentence 2 playback
\draw[<->, thin, red!65!black] (6,-0.55) -- (7,-0.55);
\node[anchor=west, font=\scriptsize, text=red!65!black] at (7.1,-0.55) {TTFA};

% with prefetching
\node[group] at (-0.25,-1.70) {With prefetching};
\node[rowlabel] at (-0.25,-2.30) {synth 1};
\filldraw[synth] (0,-2.47) rectangle (3,-2.13);
\node[rowlabel] at (-0.25,-3.05) {play 1};
\filldraw[play] (1,-3.22) rectangle (6,-2.88);
\node[rowlabel] at (-0.25,-3.80) {synth 2};
\filldraw[synth] (3,-3.97) rectangle (6,-3.63);
\node[rowlabel] at (-0.25,-4.55) {play 2};
\filldraw[play] (6,-4.72) rectangle (11,-4.38);

% timeline
\draw[axis] (0,-5.0) -- (12.4,-5.0);
\foreach \t in {0,...,12} {
  \draw[black!45, thin] (\t,-5.0) -- (\t,-5.1);
  \node[anchor=north, font=\scriptsize, text=black!65] at (\t,-5.15) {\t};
}
\node[anchor=north, font=\scriptsize, text=black!65] at (6,-5.45) {time (s)};
\end{tikzpicture}
```

These constituted the bulk of my optimizations, I explored a few other options as well
(using quantized models, tuning parameters etc.) however they provided marginal
improvements and were more trouble than they were worth so I ended up skipping them.

---

Honestly, I'm pretty happy with how the TTS works now, its much better than the one on
the app I used to use earlier, I may try out more models in the future and may discover
better ones.
