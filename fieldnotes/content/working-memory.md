---
title: Working memory for agents
date: 2026-12-21
tags: []
topics: [Agentic Memory]
home: false
---

The context window is an agent's working memory, and like human working memory
it is small, expensive and easy to pollute. Every tool result and dead-end
attempt takes up space that could hold something useful.

I'm increasingly convinced the right move is to treat the window as a cache:
keep the task state, the few facts that matter right now, and pointers to
everything else on disk or in a store.
