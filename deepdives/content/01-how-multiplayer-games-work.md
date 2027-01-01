---
title: How multi-player games work
date: 2026-12-24
tags: []
topics: [Game Servers]
home: false
---

## The (bad) ol' days 
Older games used to make use of a mesh-like topology between the different game clients,
imagine you're playing a game of Mario Kart with 9 other people, each client would have
9 outgoing connections and 9 incoming connections.

```tikz
\begin{tikzpicture}[
  client/.style={draw, thick, circle, minimum size=5.6mm, inner sep=1pt,
                 font=\scriptsize\bfseries, fill=black!4, draw=black!55},
  active/.style={draw, thick, circle, minimum size=7.5mm, inner sep=1pt,
                 font=\small\bfseries, fill=orange!22, draw=orange!75!black},
  mesh/.style={<->, draw=black!40, thin},
  bidir/.style={<->, thick, draw=orange!75!black}
]
  \foreach \i/\lab in {1/B,2/C,3/D,4/E,5/F,6/G,7/H,8/I,9/J}
    \node[client] (n\i) at ({90-(\i-1)*40}:3.10) {\lab};

  \foreach \i/\j in {
    1/2,1/3,1/4,1/5,1/6,1/7,1/8,1/9,
    2/3,2/4,2/5,2/6,2/7,2/8,2/9,
    3/4,3/5,3/6,3/7,3/8,3/9,
    4/5,4/6,4/7,4/8,4/9,
    5/6,5/7,5/8,5/9,
    6/7,6/8,6/9,
    7/8,7/9,
    8/9}
    \draw[mesh] (n\i) -- (n\j);

  \node[active] (A) at (0,0) {A};

  \foreach \i in {1,...,9}
    \draw[bidir] (A) to[bend left=8] (n\i);

  \node[anchor=west, font=\small\bfseries, text=black!85] at (4.15,2.35)
    {full mesh};
  \node[anchor=west, font=\scriptsize, text=black!65] at (4.15,1.70)
    {10 clients $\Rightarrow$ 9 connections each};

  \draw[bidir] (4.15,0.65) -- (4.95,0.65);
  \node[anchor=west, font=\scriptsize, text=black!75] at (5.10,0.65)
    {9 bidirectional links from A};
  \draw[mesh] (4.15,-0.05) -- (4.95,-0.05);
  \node[anchor=west, font=\scriptsize, text=black!75] at (5.10,-0.05)
    {every other client pair too};

  \node[anchor=west, font=\scriptsize, text=black!55] at (4.15,-1.10)
    {45 bidirectional links};
\end{tikzpicture}
```

Say the game runs at a constant rate of 60 ticks per second (i.e it updates 60 times per
second or once per 16.7 milliseconds), if they were to communicate with each other
directly (without a server in between), each time a player (say player A) pressed a
button on their controller, that input would then be routed to each of the 9 other
players whose games would then use it to simulate player A's movement on their client.

This is terrible for all sorts of reasons, for starters, there won't be just one client
pressing buttons at a time, for most games, there'll be multiple inputs by multiple
players at the same time, meaning there'll be a lot of data travelling over the wire at
any given time.

So far, we've assumed data transmission to be instantaneous, but for any real-world
scenario, there's likely to be atleast some delay. Say 9 of the 10 clients send their
data at the right time but one client ends up lagging by 2 seconds. For those 2 seconds,
none of the clients will be able to render the correct game state. Meaning, in
peer-to-peer connections, each client's update is gated by the  **slowest** client, as
you can imagine, this is terrible for real-time games.

## How does a server solve this?
In the case of a server, we cut down on the number of connections drastically, instead
of each client being connected to every other client, we now have each client maintain
one connection with the server.

```tikz
\begin{tikzpicture}[
  client/.style={draw, thick, circle, minimum size=5.6mm, inner sep=1pt,
                 font=\scriptsize\bfseries, fill=black!4, draw=black!55},
  server/.style={draw, thick, circle, minimum size=14mm, inner sep=2pt,
                 font=\scriptsize\bfseries, fill=blue!14, draw=blue!65!black},
  link/.style={<->, thick, draw=black!40}
]
  \node[server] (S) at (0,0) {server};

  \foreach \i/\lab in {1/A,2/B,3/C,4/D,5/E,6/F,7/G,8/H,9/I,10/J}
    \node[client] (n\i) at ({90-(\i-1)*36}:3.10) {\lab};

  \foreach \i in {1,...,10}
    \draw[link] (S) -- (n\i);

  \node[anchor=west, font=\small\bfseries, text=black!85] at (4.15,2.35)
    {star topology};
  \node[anchor=west, font=\scriptsize, text=black!65] at (4.15,1.70)
    {10 clients $\Rightarrow$ 1 connection each};

  \draw[link] (4.15,0.65) -- (4.95,0.65);
  \node[anchor=west, font=\scriptsize, text=black!75] at (5.10,0.65)
    {client $\leftrightarrow$ server};
  \node[anchor=west, font=\scriptsize, text=black!75] at (4.15,-0.10)
    {server relays every update};

  \node[anchor=west, font=\scriptsize, text=black!55] at (4.15,-1.60)
    {10 links total, down from 45};
\end{tikzpicture}
```

Each time a player presses a button, that keypress event is then sent to the server
which then broadcasts the new game state to every other client, all of which then render
it on their screens. Meaning, the actual game logic is executed on the server (though
there are some clever tricks the clients use to reduce the percieved latency, discussed
later) and the clients are in [Gabe Gambietta]()'s words **priveleged spectators**.

### What about lag
The server operates in discrete units of time called **timesteps** or **locksteps**,
wherein it updates the game state once per timestep.

Taking the same example from the peer-to-peer setup, say 9 of the 10 players send their
inputs (eg: move 1 step forward) while one of the clients (poor client A again :() lags
and is unable to send its request, the game progresses as if 9 of the 10 players moved
forward one block for that timestep, during the next timestep, it may recieve 2 inputs
from client A in a single timestep. Meaning A suddenly moves 2 steps while all others
moved just one, depending on how the client renders this sudden movement, it may appear
the A simply teleported 2 steps (**rubber-banding**) or slowly floated its way there,
whatever the case, the experience of the 9 other players does not suffer due to a single
bad client connection.

### Client-side interpolation
Imagine yourself as player A for a second, can you imagine pressing forward once, not
seeing anything happen, you'd press forward again right? now suddenly you move 2 steps
forward, I dont know about you but that sounds like a terrible experience.

To prevent these kinds of situations, clients perform **interpolation**, they send your
inputs to the game server but perform the same calculations the server would have done
by themselves, this keeps the perceived latency low and prevents the kind of situation
described above.

On the off-chance that the client's calculated game state does not match what the server
expects it to be, the client treates the server's game state as the source of truth,
this is called **server reconciliation** and this is part of what prevents cheating. 

A person may modify his/her copy of the client to move forward 2 steps each time the
forward button is pressed

---

### References
