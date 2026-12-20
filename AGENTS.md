# tldr

Follow [WORKFLOW.md](WORKFLOW.md) in this repository. This file adds tldr
product rules, domain language, traps and local overrides.

tldr summarizes what is behind an address: a web page or a YouTube video.
Paste a link, get one sentence and a few points in German or English. Phoenix
and LiveView, Gemini through OpenRouter, Postgres as a 24-hour cache.

See `PHOENIX.md`.

## Workflow overrides

- **Prompt verification:** Test prompt or schema changes with `mix tldr` in
  both `de` and `en` (`--language`) against a small mix of sources (essay,
  front page, thin page, German video, long video).
- **Visual QA:** Phone first, desktop second.

## What makes tldr special?

These are the promises the product is built on. Keep them intact.

### 1. Web pages and YouTube, one box

One input takes any address. Web pages are fetched and read; YouTube videos are
watched directly by Gemini (picture and sound). The reader never chooses which
kind it is.

### 2. Ten seconds to decide

One sentence and three to six short points. State what the source claims, not
what it is about. Attribute opinions to their author. When there is nothing to
summarize, say so and invent nothing.

### 3. Nothing about the reader is stored

No accounts, no history, nothing about who asked. Finished summaries are cached
for 24 hours per address and language and shared by every reader (`013`). Any
feature storing more requires an ADR first.

## A small glossary

- **address**: URL pasted by a user. UI always says "address" or "link", never
  "URL".
- **source**: **web page** or **video** (`Tldr.Source` decides).
- **summary**: **tldr** (one sentence) + **points** (`Tldr.Summary`).
- **the prompt**: system prompt and JSON schema in `Tldr.Summarizer`.
- **the key**: `OPENROUTER_API_KEY`.
- **the cache**: 24-hour Postgres summaries (`Tldr.Cache`) per address and
  language.
- **language**: `de` or `en` (`Tldr.Language`) for both UI and new summaries.

## Ways to hurt yourself

1. **Leaking or burning `OPENROUTER_API_KEY`:** Stub OpenRouter with `Req.Test`
   in every test (a test hitting the network is a bug). Run `mix tldr` on a
   handful of addresses, never a crawl.
2. **Production (`tldr.tf`):** Never deploy or edit host secrets without
   approval.

## Hit every surface

Walk this list before finishing a change and state which entries applied:

- **Both source types:** Check web pages and YouTube videos separately through
  `Tldr.Summarizer`.
- **Every failure mode:** Invalid address, 403, 404, non-HTML, empty page,
  OpenRouter error, slow video. Every `{:error, reason}` maps to a plain
  sentence in `TldrWeb.SummaryLive.message/1`, never a stack trace.
- **Both languages:** Every UI sentence lives in `TldrWeb.Words` (DE + EN;
  tested). Check prompt changes in both languages.
- **Waiting state:** Only `tldr-pulse` in `steps()` while loading; no smooth
  continuously repainting animations.
- **Phone and desktop:** Judge together, phone first.
- **Prompt output:** Compare real `mix tldr` output before and after.
- **Docs:** Keep `README.md` and ADRs in sync.

## Project invariants

- **YouTube privacy and routing:** Videos pass via `video_url` pinned to Google
  AI Studio; thumbnails proxy through `/thumbnail/:id` so browsers never talk
  to YouTube.
- **URL list and share previews:** `/<addr1><addr2>` summarizes stacked URLs
  (`011`); single cached URLs render link previews (`Layouts.share_preview/1`)
  from cache on static first response.
- **Model changes:** Changing `@model` in `Tldr.Summarizer` requires an ADR
  (`002`).
- **Design tokens and wordmark:** Theme colors in `assets/css/app.css` are
  `brand`, `bg`, `text`, `line` (never `primary`, daisyUI owns it); no dimmed
  grays except placeholders. Wordmark font (Inter Tight 700) is subsetted to
  the letters of `"tldr.tf"`.
