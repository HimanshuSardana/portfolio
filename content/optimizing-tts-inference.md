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
app I used to read books earlier had, and while it works fine, it does a sound robotic
(and I can't listen to it for hours at a time), since I was making my own app, I wanted
to try my hand at seeing if I could mimic an audiobook-like feeling using a small TTS
model, I kept my expectations low but the end result was actually really good.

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
my primary TTS model is **Phonon 31M**
