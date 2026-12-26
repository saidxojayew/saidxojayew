---
name: green-editing
description: Adds premium, smooth "green UI" motion graphics to a talking-head video (YouTube intro/outro or a vertical reel), rendered from code with headless Chrome + canvas + ffmpeg in 4K. The style has lime-and-white glossy UI, letters that fly in with a hot glow, karaoke subtitles where each spoken word lights up, design-tool selection boxes and cursors, frosted glass prompts, grids behind the speaker, white bloom / circle / card-zoom cuts and synced UI sound effects. Use this skill whenever someone wants motion graphics, animated subtitles, overlays, B-roll cutaways, an intro, an outro, a title card or "montaj"/editing done with Claude on their own talking-head footage, even if they never say "green" or "motion". Also use it when they share a video plus a script or transcript and ask to "make it look like a premium reel", "add animations" or "edit this video".
---

# Green editing — smooth UI motion for talking-head videos

This skill turns a creator's own talking-head clip into a premium motion-designed video.
- **The creator stays in their real footage.** Text and UI live in the free space beside them.
- **Cutaways happen on clean canvases:** a window-light white, a glowing lime and a dark app screen.
- **Everything moves smoothly:** it springs in, glows, settles, keeps drifting gently, and leaves with a soft blur.
- **Everything shown means what is being said** at that moment.

Everything is code: an HTML page with one canvas draws every frame, `render.mjs` drives headless Chrome frame by frame, and ffmpeg encodes it. It's free and local, with no subscriptions and no After Effects.

**How to use this file.**
1. Read Parts 1–6 before doing anything.
2. Part 8 is the toolkit: write those files out exactly as given, then build on them.
3. Work in the order of Part 1. The creator approves a storyboard before you build, and approves the result before you call it done.

---

## Setup notes
- Low memory (under 8 GB RAM): run one render at a time, build with `--scale 1`, and use 4K only for the final.
- The fonts are in this skill's `fonts/` folder (Inter, Instrument Serif italic and regular; OFL). Copy that folder into every new project. Instrument Serif has no Cyrillic: use Inter for Cyrillic text. Check o‘/g‘ spacing in stills.
- Windows: set `PYTHONUTF8=1` before Python tools, give ffmpeg `drawtext` an explicit `fontfile=`, and keep project folders on a short path.

---

## Part 1 — Workflow

### Step 0. Check the machine
You need Node 20+ (22+ preferred), ffmpeg, Google Chrome or Chromium, and Python 3 with numpy and scipy.
- **Speech-to-text (optional):** whisper.cpp.
- **Cut-outs on a Mac:** Xcode command-line tools (`swiftc`).
- **Cut-outs elsewhere:** `pip install rembg`.

```bash
node -v; ffmpeg -version | head -1; python3 -c "import numpy, scipy; print('py ok')"; ls "/Applications/Google Chrome.app" 2>/dev/null
```
If something is missing, tell the creator what to install and why, then wait.

### Step 1. Brief: ask before you design
Ask in one short message. People answer fast when the options are numbered.
1. **The clips** to animate (intro, outro, a reel), as their real files.
2. **What they say**: a script, or let you transcribe. Ask the spoken language; on-screen text is in that language.
3. **Their avatar photo**, a real photo of them. It is used everywhere a face, channel or Telegram appears.
4. **Proof assets**:
   - their real thumbnails;
   - screenshots;
   - videos they made (for example with Claude);
   - their channel, Telegram and Instagram handles;
   - the call to action (subscribe, Telegram link, comment).
5. **Format**: 16:9 YouTube (default) or 9:16 reel, and 25 or 30 fps (match the footage).

Never fill a missing asset with a stand-in: no random frames from their old videos, no generated "fake" thumbnails, no stock faces. If a shot needs proof you don't have, ask for it or choose a shot that doesn't need it.

### Step 2. Project folder
```
project/
  engine.js  kit.js  template.html  render.mjs  mix.py  matte_post.py  personmatte_dir.swift   ← Part 8
  fonts/InterVariable.ttf            (github.com/rsms/inter, OFL)
  fonts/InstrumentSerif-Italic.ttf   (fonts.google.com, OFL — optional; falls back to Didot/Georgia)
  img/avatar.png                     (square crop of their photo, head + a bit of shoulder)
  img/…                              (their thumbnails, screenshots)
  frames/<clip>/0000.jpg …           frames4k/<clip>/ …   matte/<clip>/ …   audio/   sfx/
```
Make `img/avatar.png` square, with the face centred and some space around the head. Ears must not touch the circle, because it is shown as a circle with a lime ring.

### Step 3. Prepare the media
```bash
ffmpeg -i "Intro.mp4" -vf scale=1920:1080 -q:v 2 -start_number 0 frames/intro/%04d.jpg     # 1080p frames for building
ffmpeg -i "Intro.mp4" -q:v 2 -start_number 0 frames4k/intro/%04d.jpg                      # 4K frames for the final
ffmpeg -i "Intro.mp4" -vn -ar 48000 -ac 2 audio/intro.wav                                  # the voice
ffprobe -v error -show_entries stream=width,height,r_frame_rate,nb_frames -of csv=p=0 "Intro.mp4"
```
- Frames must start at `0000`.
- Register the clip in the page with `clip('intro', <frame count>, true)`, where `true` means 4K frames exist.
- For a vertical reel, use `scale=1080:1920` and set `window.VERTICAL = true` in the page.

### Step 4. Words with timings
**With whisper.cpp:**
```bash
ffmpeg -i audio/intro.wav -ar 16000 -ac 1 audio/intro16.wav
whisper-cli -m ggml-large-v3.bin -f audio/intro16.wav -l uz --prompt "o‘zbekcha, Claude, montaj" -ml 1 -sow -dtw large.v3 -ojf -of transcript_intro
```
Use your language code; `-l uz` is Uzbek.
- **Clean the text by hand.** Speech-to-text often mangles words, so mark doubtful ones with (?) and ask the creator.
- **Check the timing.** Word times can be 0.1–0.2 s off. Check the key beats against the loudness, where deep dips are word starts:
  ```bash
  ffmpeg -i audio/intro.wav -af silencedetect=n=-35dB:d=0.12 -f null - 2>&1 | grep silence_
  ```
- **Write the beats down.** Put every beat in the page's `const B = {…}` block, commented with the spoken words. From then on, re-time only there.

### Step 5. Cut-outs (mattes)
A cut-out lets text, grids and lines sit **behind** the speaker.

**On a Mac (Apple Vision, free, on-device):**
```bash
swiftc -O personmatte_dir.swift -o personmatte_dir
./personmatte_dir frames/intro matte_raw/intro accurate
python3 matte_post.py matte_raw/intro matte/intro boxes_intro.json     # smooths flicker; boxes = head position per frame
```
**On any OS:** `rembg p -om frames/intro matte_raw/intro`, then the same `matte_post.py`.

If a laptop or desk is cut out together with the person, that's fine: lines going behind the laptop look right too.

### Step 6. Plan, then storyboard
1. **Watch the clips.** Make a contact sheet at 4 frames per second and note where the speaker is. Then measure the free zones and how bright they are: white text needs a darker area, and on bright light strips it needs a soft dark side shade.
2. **Write a shot list.**
   - Give each clause one idea, and pick its element from the recipes in Part 3.
   - The element must **say what the speaker says**. A decorative prop is wrong even if it looks nice; for example, bricks or prison bars for "problem" were rejected.
   - Use the creator's own cuts as shot boundaries.
3. **Build the first frame of every shot**, using the starter page as the base. Render stills at the key beats:
   ```bash
   node --experimental-websocket render.mjs stills page.html out/ 1.2 3.4 5.6
   ```
4. **Make a storyboard board** (one image) with:
   - every frame;
   - its time and spoken words;
   - one line on what moves.
5. **Send it and wait for an OK.** Offer 2–3 options only when there is a real choice (the colour, or the title wording).

### Step 7. Build
- Start from `template.html`. It contains every signature move, wired to beats.
- Shots are `{t0, t1, draw(x, t)}`, and transitions are `{t0, t1, a, b, mix}`.
- Name every beat with `ev()` so sounds can follow it.
- Give the creator's real cuts a soft `blurT` (0.2 s) so a cut never jumps.
- Text sits at a consistent height across shots. The upper-left band (y ≈ 330–600 of 1080) works for most centred speakers. Buttons and chips go just below the text, never on the face.

### Step 8. Review it like a picky client
1. Render a 1080p pass, around 2–3 minutes for 25 s:
   ```bash
   node --experimental-websocket render.mjs video page.html out/review.mp4 --fps 25 --scale 1 --audio audio/intro.wav
   ```
2. Check it at 4 frames per second:
   ```bash
   ffmpeg -i out/review.mp4 -vf "fps=4,scale=240:135,tile=8x6" -q:v 3 out/sheet_%02d.jpg
   ```
3. Look for:
   - text on the face;
   - words that are hard to read;
   - empty seconds, so fill them with the next idea or let a card grow;
   - hard cuts;
   - an element that doesn't match the words;
   - overlaps;
   - lime-on-lime;
   - text that is still flying in when the shot ends.
4. Fix those, then send the 1080p preview. It stays under 30 MB, so it opens on a phone.

### Step 9. Sound
```bash
node --experimental-websocket render.mjs events page.html events_intro.json
python3 mix.py cues_intro.json audio/sfx_intro.wav --lib sfx --events events_intro.json --len 24.92 --quant 25
ffmpeg -i audio/intro.wav -i audio/sfx_intro.wav -filter_complex "[0:a]apad=whole_dur=24.92[v];[1:a]volume=6dB[s];[v][s]amix=inputs=2:normalize=0:duration=first,alimiter=limit=0.89:level=false" -ar 48000 audio/mix_intro.wav
ffmpeg -i audio/mix_intro.wav -af ebur128=peak=true -f null - 2>&1 | grep -E "I:|Peak:"
```
- In the commands, `--len` and `whole_dur` are the page's total length.
- Use `apad` whenever the page is longer than the voice, for example with a title card or end card.
- See Part 4 for which sounds go where.

### Step 10. Final render and delivery
```bash
node --experimental-websocket render.mjs video page.html "renders/Intro - FINAL 4K.mp4" --fps 25 --scale 2 --audio audio/mix_intro.wav
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate -show_entries format=duration -of csv=p=0 "renders/Intro - FINAL 4K.mp4"
ffmpeg -i audio/sfx_intro.wav -af volume=6dB "renders/Intro - SFX only.wav"      # stem, so they can change SFX volume in their editor
```
- **Verify before sending:**
  - the specs: 3840×2160 (or 2160×3840), 25 fps, h264 + aac 48k, the right duration;
  - a key-frame sheet;
  - a 100% crop for sharpness.
- **Tell the creator how to use it:**
  - replace the original clip in Premiere / CapCut / DaVinci and mute its audio, because the voice is already in the new file;
  - give any length difference (a title card adds about 4 s);
  - say where the stems are.
- Name the 4K file's size: 4K files are about 100 MB, so they open on desktop only.

### Step 11. Feedback
- Apply exactly what the creator asks, keep everything they approved, and re-render.
- Write each lesson into a `NOTES.md` in the project, so the next video starts smarter.

---

## Part 2 — The look

### Colour
| Role | Value | Notes |
|---|---|---|
| Accent (lime) | `#D8FF3C` | Glowing words, chips, buttons, grids. Close to `#DDFD02`. |
| Hot | `#F6FFC2` | The highlight on glossy things, and the glow core. |
| Deep green | `#6FAE12` | Accent text on white canvases. Lime on white is unreadable. |
| Dark green | `#173A0B` | Accent text on the lime canvas. |
| Ink | `#15180F` | Text on light canvases. |
| White | `#FFFFFF` | Text on footage, with a small shadow. |

- **One accent per video.** Change it with `?acc=blue` (`#8ED8FF`) if the creator wants another colour, and add more palettes to `SPALS` in kit.js.
- **No orange-on-black-and-white looks.**
- **Never tint the speaker.**

### Type
- **Inter** carries most words.
  - Light (300) for quiet words.
  - SemiBold (560–650) for karaoke lines.
  - ExtraBold (800) for the hero word.
  - Letter-spacing is tight (−2 to −3.5%).
- **An italic serif** carries one elegant word per line: Instrument Serif, or Didot on a Mac. Mixing them in one line is the signature: "**pul** *to‘lash*", "demak *boshladik*".
- **Sizes on 1080p:**
  - quiet line 40–50;
  - karaoke 50–56;
  - hero word 110–170;
  - chips 20–26.
- **Uzbek apostrophes:** use ‘ (U+2018) for o‘/g‘ and ’ for suffixes. The kit tightens the wide serif ‘ automatically.

### Motion
These timings were measured frame by frame from the reference reels. Use the kit defaults; they already match.

| Move | Timing |
|---|---|
| Letter fly-in (`scatter`, `lineS`) | Each letter starts scattered by ±1–1.7× the font size, turned up to ±30°, scaled 1.5–2×, with a 15 px blur. It lands in 0.45–0.55 s (expo-out), staggered 0.02–0.03 s per letter. A hot white or accent glow cools over 0.75 s. |
| Karaoke word lighting | Faint (30%) → full in 0.1 s on the spoken word. Accent words glow for 0.45 s. |
| UI pop-in (`popS`, `chip`, cards) | A 0.5–0.6 s spring with about 8% overshoot, from scale 0.7, 14 px blur and a 30–60 px rise. |
| Selection box | Grows from its centre in 0.45 s, with its handles and label. |
| Cursor | Eased moves with a soft trail when fast. A click is a 0.18 s press plus a ripple ring. |
| Exit | Blur, fade and a slight rise, in 0.3 s. Often overlap it with the next entrance. |
| Cuts | Bloom 0.25–0.3 s · blur 0.2 s · flash 0.3 s · iris 0.6–0.8 s (slow start, fast end) · card zoom 0.5–0.6 s. |
| Hold | One idea for 1.5–3 s. Everything keeps drifting 2–4 px; nothing freezes. |
| Pixel burst | 14 squares on a grid, 0.75 s, on a hit word. |

### Canvases (cutaways)
- **`canvasW`:** off-white with a faint grid and soft window-light shadows. Use it for explanations, chats and editors.
- **`canvasA`:** a lime gradient with drifting light streaks. Use it for "files / resources / everything in one place".
- **`canvasD`:** a near-black app screen with a faint lime floor glow. Use it for channels, video cards and end cards.

---

## Part 3 — Recipes: what is said → what is shown
Pick by meaning. The skill's whole value is that every element says the same thing as the voice.

| When the speaker says… | Show (kit calls) |
|---|---|
| "you no longer need X / stop paying for X" | Hero words fly in, then `selBox` around X with a label. A `cursorS` with the tag "Claude" clicks, and a lime strike line draws through X while X dims. |
| "AI / Claude can do it" | `canvasW` with a glass prompt pill: `typeS` types the request, `thinking()` shows, and the send disc is clicked. `editorS` then opens on **their own clip**, and the clip splits on each word. `chip`s like Kesish / Subtitr / Effekt pop out. |
| a list of options or types | `rollS`: a tilted rolling list with blurred neighbours and a selection box on the active item, ending on the one they stress. |
| a problem, delay or excuse | `chatS` with typing dots, a "3 days later" divider and the excuse. The problem word lands in italic serif with a lime underline. |
| "all you need is A and B" | `selBox` locked onto the **real object in frame** (their laptop, phone, camera), with a chip snapping onto its corner. |
| "let's start / here we go" | `bgGrid` with lit squares **behind** them, a `guideCross` behind them, a hero lime word, `pixelBurst` and `brackets`. |
| one key word inside a sentence | `wordPill` (a one-word subtitle that follows the voice), `brackets` closing in, or `blockReveal` (a lime block sweeps over the word, then reveals it). |
| subscribe | A `glossPill` button; the cursor clicks on "obuna" and it turns dark: "Obuna bo‘ldingiz ✓", with a ring and hearts. |
| "my free lessons / my videos" | `canvasD` with their avatar header and `videoCard`s made from **their real thumbnails**. A "BEPUL" chip lands on each on the word "bepul". |
| "files / references / prompts are in my Telegram" | `canvasA` with file cards popping on each word. They drop into a glass Telegram card with their avatar (`avatarRing`), which then grows to the centre. |
| a link | A glass pill with `avatarRing`; `typeS` types the link and the cursor clicks it. |
| "write in the comments what you want next" | A glass comment card: an idea types in, likes count up, and the top one gets a selection box and an "eng ko‘p so‘ralgan" chip. |
| the speaker as "you" / a turning point | `anchorOutline`: a thin white outline with vector dots, like "selected in a design tool". **No colour on them.** |
| title card | `canvasW`, a `glossDisc` with a ring, and a glass pill over it with their avatar, typing the title. Their name sits below. |
| end card (only if asked) | `canvasD`, centred: a quiet line, a hero word with glow, then an accent word, e.g. "Bu videoni *to‘laqonli* / **Claude** / tomonidan **montaj** qilindi". |

**Cuts.**
- `bloomT` from the thing just touched (a struck word, a button).
- `irisT` from a clicked button into the next scene.
- `cardZoomT` when the shot becomes a card in the next scene (a feed or channel).
- `flashT` (lime) between big sections.
- `blurT` everywhere else.

---

## Part 4 — Rules that came from real client feedback
Each of these was a correction from a real creator. Follow the reason, not just the rule.

1. **Meaning over decoration.** Props like 3D bricks, a prison fence over a clock or random frames from old videos were rejected as "not relevant to what I said". Every element must be readable as the sentence itself.
2. **Real assets only.** Use their avatar photo for every avatar circle, their real thumbnails for every video card, and their own clip inside editors. Generated stand-ins were rejected, so ask for the real files.
3. **Don't touch the face or body with colour or lines.** A thermal or hologram tint, a neon line round the head and a grid square on the face were all removed. Guides, grids and dashed lines go **behind** the speaker: draw them, then `person(x, clip, t)` on top, then `sideShade`.
4. **Text in free zones, at consistent heights.** Text plus a button sit together in the same band as the other text blocks; a button doesn't float alone near the desk. Never put text on the face.
5. **Readable on any background.**
   - On footage: a soft dark side shade (`sideShade`) and a small text shadow. White gradient washes look cheap.
   - On light canvases: accent text switches to deep or dark green.
6. **Premium, not "web UI".**
   - Flat boxes and pills look cheap.
   - Use depth: frosted glass, gloss, soft shadows, glow, a grain-free clean canvas, and slow drift.
7. **Storyboard first, then build. Apply feedback exactly.** "Fix there, rest is perfect" means touch nothing else.
8. **Screen recordings stay perfectly still.** Only overlays move; no zoom or push-in.
9. **No end screen unless asked.** An end card is built only when the creator asks for one.
10. **Proofread on-screen text.** When the creator dictates text with typos, fix the spelling and tell them what you changed.
11. **Other creators' videos are style references only.** Never put their footage, logo, handle or design inside the creator's video.

---

## Part 5 — Sound
Use the creator's own SFX packs, kept in `sfx/`. `mix.py` matches a cue's `file` by **part of the file name**, and the first match in sorted order wins. Use `pick: n` when names overlap (for example "Smooth Pop" also matches "Premium And Smooth Pop").

| Moment | Sound | Level (dB, before the +6 dB mix) |
|---|---|---|
| a hero word lands | a soft premium pop | −23 to −26 |
| karaoke accent word | a high click | −31 to −35 |
| selection box / a chip lands | a UI select / granular click | −27 to −30 |
| cursor click / send | a mouse click + UI enter | −23 to −27 |
| typing | a type-and-delete UI sound, cut to the typing length (`dur`) | −31 |
| a cut on the timeline | a digital click, pitch 1.0 / 1.06 / 1.12 | −26 to −27 |
| a chat message | a smooth pop (outgoing) and a normal pop (reply) | −27 / −28 |
| a list step | a tiny tick, pitch rising 2% per step | −33 |
| bloom / iris / blur cut | a "smooth like butter" / simple whoosh on the peak | −26 to −30 |
| a strike line / grid drawing | a UI stretch | −30 to −33 |
| a hero word after a pause | a short riser ending on the word (`align: "end"`) | −31 |

- The voice always wins. Keep SFX about 9 dB or more under the voice peaks.
- Keep the creator's own loudness: measure the voice first and don't pull it down.
- Peaks go to about −1 dB with the limiter.
- Every cue in `mix.py` prints its offset; all should read 0.0 ms.

---

## Part 6 — Quality checklist (before sending anything)
- [ ] Every element says what is being said at that moment.
- [ ] Real avatar, real thumbnails, real clips. No stand-ins.
- [ ] Nothing coloured or drawn on the face or body. Grids, lines and guides are behind the speaker.
- [ ] Text is readable (shade and shadow on footage, deep green on light canvases), in free zones, at consistent heights.
- [ ] Nothing is still flying in when its shot ends, and no hard cuts (blur at the creator's own cuts).
- [ ] No empty stretches longer than about 1.5 s on a cutaway: let the next idea in, or grow a card.
- [ ] Uzbek apostrophes ‘ ’ are correct and there are no typos.
- [ ] 4K 3840×2160 (or 2160×3840 for reels), 25/30 fps, h264 + aac 48k, the right duration.
- [ ] SFX sit on the beats (0.0 ms offsets), the voice is clear, peaks are about −1 dB.
- [ ] A contact sheet and a 100% crop were checked by eye. Previews under 30 MB were sent for the phone.

## Troubleshooting
- **`WebSocket is not defined`:** run node with `--experimental-websocket` (Node 20), or use Node 22+.
- **Black or missing frames:** the frames don't start at `0000`, or the frame count in `clip()` is too high.
- **The serif looks like Times:** put `InstrumentSerif-Italic.ttf` in `fonts/`, or use a Mac (Didot).
- **The cut-out flickers:** run `matte_post.py` (temporal smoothing). Use `accurate` quality in Vision.
- **The render is slow:** build with `--scale 1` stills, and render 4K only at the end. 4K takes about 11 min for 25 s.
- **Lime text is invisible:** you are on a white or lime canvas, so use `SP.deep` / `SP.dark`, or `accCol` in `karaoke`.

---

## Part 7 — Kit reference (kit.js)
All coordinates are in 1920×1080 design space (1080×1920 for reels). `t` is the clip time in seconds; `t0` is when a thing starts; `t1` (optional) is when it leaves.

| Function | What it does |
|---|---|
| `scatter(x, text, X, Y, t, t0, {size, kind:'sans'\|'serif', w, col, glow, stagger, dur, t1})` | Letters fly in, glow, then settle. Returns the width. |
| `lineS(x, [{s, t, kind, w, size, col, glow}], X, Y, t, {size, align, alpha})` | A mixed sans/serif line on one baseline. |
| `karaoke(x, [[word, t, 'acc'?]], X, Y, t, {size, w, maxW, col, dim, accCol, align, t0, t1})` | A faint line where words light up as spoken. |
| `wordPill(x, [[word, t]], cx, cy, t, {size, t1})` | A one-word subtitle pill that follows the voice. |
| `selBox(x, R, t, t0, {label, dims, mid, col, t1})` | A design-tool selection box with handles. |
| `cursorS(x, [[t, x, y]…], t, {clicks:[t], tag, tagBg, t1})` | A cursor with a name tag, eased path and click ripples. |
| `chip(x, label, cx, cy, t, t0, {icon, style:'acc'\|'white'\|'dark'\|'glass', rot, size, t1})` | A tilted pill that springs in. |
| `popS(x, t, t0, cx, cy, fn, {s0, rise, rot, d, t1})` | Spring-in wrapper: draw anything around (0,0) inside `fn`. |
| `glassS(x, {X, Y, w, h, r}, {dark, tint})` | Frosted glass that blurs what is behind it. |
| `glossDisc(x, cx, cy, r, t, {ring})` · `glossPill(x, R, label, {icon, dark})` | Glossy 3D accent button and disc. |
| `typeS(x, text, X, Y, t, t0, charsPerSec, {size, w})` | Typed text with an accent tail and a caret. |
| `thinking(x, X, Y, t, t0, label, {t1})` | An AI "thinking…" status. |
| `chatS(x, R, [title, subtitle], msgs, t, t0)` | A frosted chat; msgs `{side:'r'\|'l'\|'day', text, t, typing:[t0,t1], time}`. |
| `editorS(x, R, clip, clipTime, t, t0, [[fraction, t]…], {dur})` | A video editor showing their clip; it splits at the cuts. |
| `rollS(x, items, X, Y, t, t0, step, stopIndex, {tilt, gap, t1})` | A rolling list with a selection box. |
| `videoCard(x, src, title, sub, cx, cy, w, t, t0, {tag, tagT, rot, dark})` | A card for one of their real videos. |
| `avatarRing(x, cx, cy, r, {badge})` · `faceDot(x, cx, cy, r)` | Their avatar in a lime ring, or plain. |
| `bgGrid(x, t, t0, {lit:[[col,row,t]], cell, cx, cy, lineA, t1})` | A wall grid with lit squares. **Draw it before `person()`.** |
| `guideCross(x, cx, cy, t, t0)` · `plusMarks(x, R, t, t0)` | Thin guides. **Draw them before `person()`.** |
| `person(x, clip, t)` | The speaker cut out, drawn on top (for depth). |
| `anchorOutline(x, clip, t, alpha, {maxY})` | A thin white outline with vector dots (no colour). |
| `sideShade(x, 'left'\|'right'\|'bottom', strength, t, t0)` | A soft dark side for readable white text. |
| `brackets(x, R, t, t0)` · `blockReveal(x, R, t, t0)` + `blockShows(t, t0)` · `pixelBurst(x, cx, cy, t, t0)` | Emphasis moves. |
| `canvasW(x, t)` · `canvasA(x, t)` · `canvasD(x, t)` | The three cutaway backgrounds. |
| `footS(x, clip, t, {blur, push, dark})` | Footage, with an optional blur (focus pull). |
| `bloomT` · `blurT` · `flashT` · `irisT(x, A, B, p, cx, cy)` · `cardZoomT(x, A, B, p, R, dir)` | Transitions for `TRANS`. |
| `ev(name, t)` | Names a beat for sound sync. `clip(name, frames, has4k)` registers footage. |

---

## Part 8 — Toolkit files
Write each file below into the project folder exactly as given. Do not retype or "improve" them from memory: these are the tested versions.

### `engine.js`
The timeline: clips, frames, cut-out, events, shots and transitions.

````js
// engine.js — a tiny canvas timeline for code-rendered motion (green-editing skill).
// Page contract (render.mjs): canvas #c, window.renderAt(t), window.TOTAL, window.ready, window.EVENTS, ?t= still, ?scale=2 for 4K.
// Before this file, a page may set: window.VERTICAL = true (1080x1920 reels), window.FPS = 25 (or 30).
const VERT = window.VERTICAL === true;
const W = VERT ? 1080 : 1920, H = VERT ? 1920 : 1080, FPS = window.FPS || 25;
const QS = new URLSearchParams(location.search);
const SCALE = +(QS.get('scale') || 1);
const cv = document.getElementById('c');
cv.width = W * SCALE; cv.height = H * SCALE; cv.style.width = '100%';
const ctx = cv.getContext('2d');

// ---------- maths ----------
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v));
const lerp = (a, b, p) => a + (b - a) * p;
const prog = (t, t0, t1) => clamp((t - t0) / (t1 - t0));
const easeOut = p => 1 - Math.pow(1 - p, 3);
const easeIn = p => p * p * p;
const easeInOut = p => p < .5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2;
const expoOut = p => p >= 1 ? 1 : 1 - Math.pow(2, -10 * p);
const rand = seed => { let s = seed >>> 0 || 1; return () => { s = (Math.imul(s, 16807) % 2147483647); return (s - 1) / 2147483646; }; };
const pad4 = n => String(n).padStart(4, '0');

// ---------- buffers ----------
function makeBuf() { const c = document.createElement('canvas'); c.width = W * SCALE; c.height = H * SCALE; return [c, c.getContext('2d')]; }
function begin(x) { x.setTransform(SCALE, 0, 0, SCALE, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.filter = 'none'; x.imageSmoothingEnabled = true; }
function clear(x, col = '#000') { x.save(); x.setTransform(1, 0, 0, 1, 0, 0); x.fillStyle = col; x.fillRect(0, 0, x.canvas.width, x.canvas.height); x.restore(); }
const [bufA, ax] = makeBuf(), [bufB, bx] = makeBuf(), [bufP, pxx] = makeBuf();

// ---------- images (a small cache: 4K frames are big) ----------
const cache = new Map(), order = [];
function img(src) {
  if (cache.has(src)) return cache.get(src);
  const p = new Promise(res => { const i = new Image(); i.onload = () => res(i); i.onerror = () => { console.warn('missing', src); res(null); }; i.src = src; });
  cache.set(src, p); order.push(src);
  while (order.length > (SCALE > 1 ? 14 : 90)) cache.delete(order.shift());
  return p;
}

// ---------- clips: frames/<clip>/0000.jpg (1080p), frames4k/<clip>/ (used when ?scale=2), matte/<clip>/0000.png ----------
const CLIPS = {};                                       // name → frame count; register with clip('intro', 523, true)
function clip(name, frames, has4k = false) { CLIPS[name] = { n: frames, k4: has4k }; }
const fidx = (c, t) => clamp(Math.floor(t * FPS), 0, CLIPS[c].n - 1);
const frameSrc = (c, t) => `${SCALE > 1 && CLIPS[c].k4 ? 'frames4k' : 'frames'}/${c}/${pad4(fidx(c, t))}.jpg`;
const matteSrc = (c, t) => `matte/${c}/${pad4(fidx(c, t))}.png`;

async function footage(x, c, t) { const F = await img(frameSrc(c, t)); if (F) x.drawImage(F, 0, 0, W, H); }
// the speaker cut out with the matte, drawn over whatever is already on the canvas (put grids / lines BEHIND them)
async function person(x, c, t) {
  const [F, M] = await Promise.all([img(frameSrc(c, t)), img(matteSrc(c, t))]); if (!F || !M) return;
  pxx.setTransform(1, 0, 0, 1, 0, 0); pxx.globalCompositeOperation = 'source-over'; pxx.clearRect(0, 0, bufP.width, bufP.height);
  pxx.drawImage(F, 0, 0, bufP.width, bufP.height); pxx.globalCompositeOperation = 'destination-in'; pxx.drawImage(M, 0, 0, bufP.width, bufP.height);
  pxx.globalCompositeOperation = 'source-over';
  x.drawImage(bufP, 0, 0, W, H);
}

// ---------- events (named beats → sound cues) ----------
window.EVENTS = [];
function ev(name, t) { if (!window.EVENTS.some(e => e.name === name && e.t === t)) window.EVENTS.push({ name, t }); return t; }

// ---------- timeline: shots [{t0, t1, draw(x, t)}], transitions [{t0, t1, a, b, mix(x, A, B, p, t)}] ----------
let READY = [];                                          // kits push promises (fonts, images) here
function setup(total, shots, trans = []) {
  window.TOTAL = total;
  const ready = Promise.all(READY);
  window.renderAt = async t => {
    await ready; begin(ctx); clear(ctx);
    const tr = trans.find(z => t >= z.t0 && t < z.t1);
    if (tr) { begin(ax); clear(ax); begin(bx); clear(bx); await tr.a(ax, t); await tr.b(bx, t); await tr.mix(ctx, bufA, bufB, prog(t, tr.t0, tr.t1), t); }
    else { const sh = shots.find(z => t >= z.t0 && t < z.t1) || shots[shots.length - 1]; await sh.draw(ctx, t); }
  };
  window.ready = ready.then(() => true);
  const t = QS.get('t'); if (t !== null) window.ready.then(() => window.renderAt(+t));
}
````

### `kit.js`
The look: every move in Parts 2, 3 and 7.

````js
// kit.js — the "green editing" smooth-UI motion kit (load after engine.js).
// Look: letters fly in from scattered spots with a hot glow and land in their colour; one line mixes a clean sans (Inter)
// with an elegant italic serif; faint karaoke lines where each spoken word lights up; design-tool UI (selection boxes
// with handles, cursors with name tags, tilted chips, typing prompts); frosted glass; glossy lime 3D buttons with a thin
// ring; window-light / lime / dark canvases; grids that sit BEHIND the speaker; soft bloom, blur, iris and card-zoom cuts.
// Everything keeps drifting slowly after it lands — nothing stops dead.
// Page options: ?acc=lime|blue · window.AVATAR = 'img/avatar.png' (square photo of the creator) before loading the kit.

// ---------- fonts: Inter (OFL) for the clean words, an italic serif for the elegant words ----------
// fonts/InterVariable.ttf (github.com/rsms/inter) and, if you have it, fonts/InstrumentSerif-Italic.ttf (Google Fonts, OFL).
// Without the serif file it falls back to Didot (macOS) / Georgia.
const SERIF = '"GSerif", Didot, "Bodoni 72", Georgia, serif';
const loadFont = (fam, url, d) => new FontFace(fam, `url(${url})`, d).load().then(f => document.fonts.add(f)).catch(() => console.warn('font missing', url));
READY.push(loadFont('IN', 'fonts/InterVariable.ttf', { weight: '100 900' }), loadFont('GSerif', 'fonts/InstrumentSerif-Italic.ttf', { style: 'italic' }),
  loadFont('GSerif', 'fonts/InstrumentSerif-Regular.ttf', { style: 'normal' }));
const SPALS = {
  lime: { acc: '#D8FF3C', hot: '#F6FFC2', deep: '#6FAE12', dark: '#173A0B', olive: '#6C8A2C', glow: '206,255,60', bgA: '#EEFFB0', bgB: '#A9E22C', ink: '#15180F' },
  blue: { acc: '#8ED8FF', hot: '#E8F8FF', deep: '#2E7FD8', dark: '#0C2340', olive: '#47698A', glow: '120,205,255', bgA: '#D8F0FF', bgB: '#62AEEA', ink: '#0E1622' },
};
const SP = SPALS[QS.get('acc') || 'lime'] || SPALS.lime;

// ---------- motion ----------
const backOut = p => { const c1 = 1.5, c3 = c1 + 1; return 1 + c3 * Math.pow(p - 1, 3) + c1 * Math.pow(p - 1, 2); };
const hashStr = s => [...s].reduce((a, c) => Math.imul(a ^ c.charCodeAt(0), 2654435761) >>> 0, 7);
const drift = (t, seed, amp = 4) => [Math.sin(t * .7 + seed) * amp, Math.cos(t * .55 + seed * 1.7) * amp];
const outP = (t, t1, d = .3) => t1 == null ? 0 : clamp((t - t1) / d);          // 0 → 1 after t1 (exit)

// ---------- type ----------
function fnt(x, kind, size, w = 600) {
  if (kind === 'serif') { x.font = `italic 400 ${size}px ${SERIF}`; x.letterSpacing = (-.01 * size).toFixed(2) + 'px'; }
  else if (kind === 'serifR') { x.font = `400 ${size}px ${SERIF}`; x.letterSpacing = (-.01 * size).toFixed(2) + 'px'; }
  else { x.font = `${w} ${size}px IN`; x.letterSpacing = (-(w >= 600 ? .035 : .02) * size).toFixed(2) + 'px'; }
  x.textBaseline = 'alphabetic'; x.textAlign = 'left';
}
function segW(x, s, kind, size, w) { x.save(); fnt(x, kind, size, w); const n = [...s].filter(c => c === '‘' || c === '’').length; const v = x.measureText(s).width - (kind.startsWith('serif') ? size * .22 * n : 0); x.restore(); return v; }
// letters fly in from scattered positions (blur, rotation, scale) and land with a hot glow that cools into the colour.
// o: size, kind ('sans'|'serif'), w, col, stagger, dur, spread, glow (true → accent glow), t1 (exit), seed, hotCol
function scatter(x, s, X, Y, t, t0, o = {}) {
  const size = o.size ?? 60, kind = o.kind ?? 'sans', w = o.w ?? 600, col = o.col ?? '#FFFFFF', st = o.stagger ?? .026, d = o.dur ?? .55, sp = o.spread ?? 1;
  const full = segW(x, s, kind, size, w);
  if (t < t0) return full; const ex = outP(t, o.t1, o.outD ?? .32); if (ex >= 1) return full;
  const r = rand(o.seed ?? hashStr(s) + Math.round(X)), [ddx, ddy] = o.drift === false ? [0, 0] : drift(t, (o.seed ?? 3) + X * .01, o.driftAmp ?? 2.5);
  x.save(); fnt(x, kind, size, w);
  [...s].forEach((ch, i) => {
    const R = [r(), r(), r(), r(), r()]; if (ch === ' ') return;
    const ti = t0 + i * st, p = clamp((t - ti) / d); if (p <= 0) return;
    const apo = c => c === '‘' || c === '’', adj = kind.startsWith('serif') ? size * .11 : 0, nA = [...s.slice(0, i)].filter(apo).length;
    const e = expoOut(p), xi = x.measureText(s.slice(0, i)).width - adj * nA * 2 + (apo(ch) ? -adj : 0), cw = x.measureText(ch).width;
    const dx = (R[0] - .5) * size * 1.7 * sp, dy = (R[1] - .35) * size * 1.3 * sp, rot = (R[2] - .5) * 1.1 * sp, sc = 1.45 + R[3] * .7;
    const a = clamp(p * 2.6) * (1 - ex) * (o.alpha ?? 1); if (a <= 0) return;
    const bl = ((1 - e) * 15 + ex * 14) * (o.blurK ?? 1), hot = clamp(1 - (t - ti) / (o.hotD ?? .75));
    x.save(); x.globalAlpha *= a;
    x.translate(X + ddx + xi + cw / 2 + dx * (1 - e), Y + ddy + dy * (1 - e) - ex * size * .25); x.rotate(rot * (1 - e)); const ss = lerp(sc, 1, e) * lerp(1, 1.08, ex); x.scale(ss, ss);
    if (bl > .4) x.filter = `blur(${(bl * SCALE).toFixed(1)}px)`;
    if (o.glow) { x.shadowColor = `rgba(${SP.glow},${(.35 + hot * .6).toFixed(2)})`; x.shadowBlur = size * (.22 + hot * .55) * SCALE; }
    else if (o.shadow !== false && col.toUpperCase() === '#FFFFFF') { x.shadowColor = 'rgba(0,0,0,.45)'; x.shadowBlur = size * .16 * SCALE; x.shadowOffsetY = size * .03 * SCALE; }
    x.fillStyle = col; x.fillText(ch, -cw / 2, 0);
    if (hot > .02 && o.hotCol !== false) { x.shadowBlur = 0; x.globalAlpha *= hot * .85; x.fillStyle = o.hotCol ?? '#FFFFFF'; x.fillText(ch, -cw / 2, 0); }
    x.restore();
  });
  x.restore(); return full;
}
// a line of mixed segments on one baseline: segs = [{ s, t, kind, w, size, col, glow, gap }]; align 'left' | 'center' | 'right'
function lineS(x, segs, X, Y, t, o = {}) {
  const ws = segs.map(g => segW(x, g.s, g.kind ?? 'sans', g.size ?? o.size ?? 60, g.w ?? 600));
  const gaps = segs.map((g, i) => i ? (g.gap ?? (g.size ?? o.size ?? 60) * .26) : 0), tot = ws.reduce((a, b) => a + b, 0) + gaps.reduce((a, b) => a + b, 0);
  let cx = o.align === 'center' ? X - tot / 2 : o.align === 'right' ? X - tot : X;
  segs.forEach((g, i) => { cx += gaps[i]; scatter(x, g.s, cx, Y + (g.dy ?? 0), t, g.t, { size: g.size ?? o.size, kind: g.kind, w: g.w, col: g.col, glow: g.glow, t1: g.t1 ?? o.t1, seed: i * 7 + 1, spread: g.spread ?? o.spread, alpha: o.alpha }); cx += ws[i]; });
  return tot;
}
// karaoke: the whole line is there faint, each word lights up on its time (accent words in lime with a glow flash)
// words = [[w, t, 'acc'?], …]; o: size, w, kind, t0 (faint in), t1 (exit), maxW, lh, col, dim
function karaoke(x, words, X, Y, t, o = {}) {
  const size = o.size ?? 44, t0 = o.t0 ?? words[0][1] - .25; if (t < t0) return; const ex = outP(t, o.t1); if (ex >= 1) return;
  x.save(); fnt(x, o.kind ?? 'sans', size, o.w ?? 560); const sp = size * .28, lh = o.lh ?? size * 1.18;
  const lines = [[]]; let lw = 0; words.forEach(wd => { const ww = x.measureText(wd[0]).width; if (o.maxW && lw + ww > o.maxW && lines[lines.length - 1].length) { lines.push([]); lw = 0; } lines[lines.length - 1].push([wd[0], wd[1], wd[2] ?? '', ww]); lw += ww + sp; });
  lines.forEach((L, li) => {
    const tot = L.reduce((a, b) => a + b[3], 0) + sp * (L.length - 1); let cx = o.align === 'center' ? X - tot / 2 : o.align === 'right' ? X - tot : X;
    L.forEach(([wd, wt, kind, ww], k) => {
      const fa = clamp((t - t0 - (li * 3 + k) * .03) / .3); const on = clamp((t - wt) / .12), flash = clamp(1 - (t - wt) / .45) * (t >= wt ? 1 : 0);
      const a = (lerp(o.dim ?? .3, 1, on)) * fa * (1 - ex); if (a <= 0) { cx += ww + sp; return; }
      x.save(); x.globalAlpha = a; const bl = (1 - fa) * 8 + ex * 10; if (bl > .3) x.filter = `blur(${(bl * SCALE).toFixed(1)}px)`;
      const yy = Y + li * lh - on * 0 + (1 - on) * 3 - ex * 10, accent = kind === 'acc';
      if (accent && on > 0 && !o.accCol) { x.shadowColor = `rgba(${SP.glow},${(.25 + flash * .6).toFixed(2)})`; x.shadowBlur = size * (.25 + flash * .6) * SCALE; }
      else if (flash > 0) { x.shadowColor = `rgba(255,255,255,${(flash * .7).toFixed(2)})`; x.shadowBlur = size * .5 * flash * SCALE; }
      else if (!o.col) { x.shadowColor = 'rgba(0,0,0,.45)'; x.shadowBlur = size * .16 * SCALE; }
      x.fillStyle = accent && on > 0 ? (o.accCol ?? SP.acc) : (o.col ?? '#FFFFFF'); x.fillText(wd, cx, yy); x.restore(); cx += ww + sp;
    });
  });
  x.restore();
}

// ---------- design-tool UI ----------
// a selection box with corner handles (Figma-like) that grows from its centre; optional label tag and size readout
function selBox(x, R, t, t0, o = {}) {
  if (t < t0) return; const e = expoOut(clamp((t - t0) / .45)), ex = outP(t, o.t1); if (ex >= 1) return; const col = o.col ?? SP.acc;
  const cx = R.X + R.w / 2, cy = R.Y + R.h / 2, w = R.w * lerp(.2, 1, e), h = R.h * lerp(.2, 1, e), X = cx - w / 2, Y = cy - h / 2;
  x.save(); x.globalAlpha *= clamp(e * 3) * (1 - ex); x.lineWidth = o.lw ?? 2; x.strokeStyle = col;
  if (o.glow) { x.shadowColor = `rgba(${SP.glow},.6)`; x.shadowBlur = 12 * SCALE; }
  x.strokeRect(X, Y, w, h); x.shadowBlur = 0;
  const hs = o.hs ?? 11; [[X, Y], [X + w, Y], [X, Y + h], [X + w, Y + h]].concat(o.mid ? [[X + w / 2, Y], [X + w / 2, Y + h], [X, Y + h / 2], [X + w, Y + h / 2]] : []).forEach(([a, b]) => {
    x.fillStyle = '#FFFFFF'; x.fillRect(a - hs / 2, b - hs / 2, hs, hs); x.lineWidth = 1.6; x.strokeRect(a - hs / 2, b - hs / 2, hs, hs); });
  if (o.label && e > .5) { const la = clamp((e - .5) * 2); x.globalAlpha *= la; fnt(x, 'sans', 17, 600); const lw2 = x.measureText(o.label).width;
    x.fillStyle = col; rr(x, X, Y - 34, lw2 + 22, 26, 6); x.fill(); x.fillStyle = SP.ink; x.fillText(o.label, X + 11, Y - 15.5); }
  if (o.dims && e > .7) { fnt(x, 'sans', 15, 600); const s = `${Math.round(R.w)} × ${Math.round(R.h)}`, sw = x.measureText(s).width; x.fillStyle = col; rr(x, cx - sw / 2 - 10, Y + h + 12, sw + 20, 24, 6); x.fill(); x.fillStyle = SP.ink; x.fillText(s, cx - sw / 2, Y + h + 29); }
  x.restore();
}
function rr(x, X, Y, w, h, r) { x.beginPath(); x.roundRect(X, Y, w, h, r); }
// an arrow cursor that follows keys [[t, x, y], …] with eased moves, a soft trail when fast, a press on clicks and a name tag
function cursorS(x, keys, t, o = {}) {
  if (t < keys[0][0] - .001) return; if (o.t1 != null && t > o.t1 + .25) return;
  const at = tt => { let k = keys.findIndex(q => q[0] > tt); if (k === -1) return keys[keys.length - 1].slice(1); if (k === 0) return keys[0].slice(1); const [ta, xa, ya] = keys[k - 1], [tb, xb, yb] = keys[k], p = easeInOut(clamp((tt - ta) / (tb - ta))); return [lerp(xa, xb, p), lerp(ya, yb, p)]; };
  const fade = clamp((t - keys[0][0]) / .15) * (1 - outP(t, o.t1, .25));
  const press = (o.clicks ?? []).reduce((m, c) => Math.max(m, t >= c && t < c + .18 ? Math.sin((t - c) / .18 * Math.PI) : 0), 0);
  const draw = (px, py, a, s) => { x.save(); x.globalAlpha *= a; x.translate(px, py); x.scale(s, s); x.rotate(-.12);
    x.shadowColor = 'rgba(0,0,0,.35)'; x.shadowBlur = 10 * SCALE; x.shadowOffsetY = 3 * SCALE;
    x.beginPath(); x.moveTo(0, 0); x.lineTo(0, 30); x.lineTo(8, 23); x.lineTo(14, 36); x.lineTo(20, 33); x.lineTo(14, 21); x.lineTo(25, 21); x.closePath();
    x.fillStyle = o.fill ?? '#FFFFFF'; x.fill(); x.shadowColor = 'transparent'; x.lineWidth = 2.2; x.strokeStyle = o.stroke ?? '#111'; x.lineJoin = 'round'; x.stroke(); x.restore(); };
  const [px, py] = at(t), [qx, qy] = at(t - .04), sp = Math.hypot(px - qx, py - qy);
  if (sp > 6) for (let k = 3; k >= 1; k--) { const [gx, gy] = at(t - k * .025); draw(gx, gy, fade * .12, 1); }
  (o.clicks ?? []).forEach(c => ringS(x, px + 2, py + 2, 16, t, c, o.ringCol ?? SP.acc));
  draw(px, py, fade, 1 - press * .16);
  if (o.tag) { x.save(); x.globalAlpha *= fade; fnt(x, 'sans', 17, 650); const tw = x.measureText(o.tag).width; x.fillStyle = o.tagBg ?? SP.acc; rr(x, px + 20, py + 34, tw + 22, 28, 14); x.fill(); x.fillStyle = o.tagCol ?? SP.ink; x.fillText(o.tag, px + 31, py + 54); x.restore(); }
}
function ringS(x, cx, cy, r0, t, t0, col = SP.acc) { if (t < t0) return; const p = clamp((t - t0) / .65); if (p >= 1) return;
  x.save(); x.globalAlpha *= (1 - p) * .9; x.beginPath(); x.arc(cx, cy, r0 * (1 + easeOut(p) * 2.4), 0, 6.283); x.lineWidth = 3.5 * (1 - p) + .8; x.strokeStyle = col; x.stroke(); x.restore(); }
// small line icons for chips (48-unit box, centred)
function ico(x, name, cx, cy, s, col) {
  x.save(); x.translate(cx, cy); x.scale(s / 48, s / 48); x.strokeStyle = col; x.fillStyle = col; x.lineWidth = 4; x.lineCap = 'round'; x.lineJoin = 'round'; x.beginPath();
  if (name === 'check') { x.moveTo(-13, 1); x.lineTo(-4, 10); x.lineTo(14, -10); x.stroke(); }
  else if (name === 'plus') { x.moveTo(-12, 0); x.lineTo(12, 0); x.moveTo(0, -12); x.lineTo(0, 12); x.stroke(); }
  else if (name === 'play') { x.moveTo(-8, -12); x.lineTo(13, 0); x.lineTo(-8, 12); x.closePath(); x.fill(); }
  else if (name === 'cut') { x.arc(-9, 11, 6, 0, 6.283); x.moveTo(15, 11); x.arc(9, 11, 6, 0, 6.283); x.moveTo(-5, 6); x.lineTo(10, -14); x.moveTo(5, 6); x.lineTo(-10, -14); x.stroke(); }
  else if (name === 'spark') { for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; x.moveTo(Math.cos(a) * 4, Math.sin(a) * 4); x.lineTo(Math.cos(a) * 16, Math.sin(a) * 16); } x.lineWidth = 5; x.stroke(); }
  else if (name === 'wand') { x.moveTo(-14, 14); x.lineTo(8, -8); x.stroke(); x.beginPath(); x.moveTo(12, -18); x.lineTo(13.5, -13.5); x.lineTo(18, -12); x.lineTo(13.5, -10.5); x.lineTo(12, -6); x.lineTo(10.5, -10.5); x.lineTo(6, -12); x.lineTo(10.5, -13.5); x.closePath(); x.fill(); }
  else if (name === 'text') { x.moveTo(-12, -12); x.lineTo(12, -12); x.moveTo(0, -12); x.lineTo(0, 14); x.stroke(); }
  else if (name === 'send') { x.moveTo(0, 12); x.lineTo(0, -12); x.moveTo(-9, -3); x.lineTo(0, -12); x.lineTo(9, -3); x.stroke(); }
  else if (name === 'plane') { x.moveTo(-16, -2); x.lineTo(16, -14); x.lineTo(8, 14); x.lineTo(1, 3); x.closePath(); x.fill(); x.beginPath(); x.strokeStyle = col; x.moveTo(1, 3); x.lineTo(16, -14); x.lineWidth = 2; x.stroke(); }
  else if (name === 'heart') { x.moveTo(0, 14); x.bezierCurveTo(-24, -2, -12, -20, 0, -8); x.bezierCurveTo(12, -20, 24, -2, 0, 14); x.fill(); }
  else if (name === 'dot') { x.arc(0, 0, 7, 0, 6.283); x.fill(); }
  else if (name === 'folder') { x.moveTo(-18, -12); x.lineTo(-6, -12); x.lineTo(-2, -7); x.lineTo(18, -7); x.lineTo(18, 14); x.lineTo(-18, 14); x.closePath(); x.stroke(); }
  else if (name === 'wave') { [-14, -7, 0, 7, 14].forEach((a, k) => { const hh = [6, 14, 18, 10, 5][k]; x.moveTo(a, -hh); x.lineTo(a, hh); }); x.stroke(); }
  else if (name === 'doc') { x.roundRect(-13, -17, 26, 34, 4); x.moveTo(-7, -7); x.lineTo(7, -7); x.moveTo(-7, 0); x.lineTo(7, 0); x.moveTo(-7, 7); x.lineTo(3, 7); x.stroke(); }
  x.restore();
}
// a chip (pill) with icon and label that pops in with a spring and a blur, tilted, then floats. o.style: 'acc' | 'glass' | 'dark' | 'white'
function chip(x, label, cx, cy, t, t0, o = {}) {
  if (t < t0) return; const p = clamp((t - t0) / (o.d ?? .5)), e = backOut(p), ex = outP(t, o.t1); if (ex >= 1) return;
  const size = o.size ?? 22, style = o.style ?? 'acc'; x.save(); fnt(x, 'sans', size, 620); const tw = x.measureText(label).width, ic = o.icon ? size * 1.25 : 0;
  const w = tw + size * 1.3 + (ic ? ic + size * .35 : 0), h = size * 1.9, [ddx, ddy] = drift(t, cx * .013, o.float ?? 3);
  x.translate(cx + ddx, cy + ddy - ex * 14); x.rotate((o.rot ?? 0) * Math.PI / 180); const s = lerp(.45, 1, e) * lerp(1, .9, ex); x.scale(s, s);
  x.globalAlpha *= clamp(p * 3) * (1 - ex); const bl = Math.max(0, 1 - p * 2.5) * 10 + ex * 10; if (bl > .3) x.filter = `blur(${(bl * SCALE).toFixed(1)}px)`;
  const R = { X: -w / 2, Y: -h / 2, w, h };
  if (style === 'acc') { x.shadowColor = `rgba(${SP.glow},.55)`; x.shadowBlur = 22 * SCALE; x.shadowOffsetY = 6 * SCALE; const g = x.createLinearGradient(0, R.Y, 0, R.Y + h); g.addColorStop(0, SP.hot); g.addColorStop(.35, SP.acc); g.addColorStop(1, SP.deep); x.fillStyle = g; }
  else if (style === 'dark') { x.shadowColor = 'rgba(0,0,0,.35)'; x.shadowBlur = 18 * SCALE; x.shadowOffsetY = 6 * SCALE; x.fillStyle = 'rgba(18,20,16,.82)'; }
  else if (style === 'white') { x.shadowColor = 'rgba(20,30,10,.18)'; x.shadowBlur = 20 * SCALE; x.shadowOffsetY = 6 * SCALE; x.fillStyle = '#FFFFFF'; }
  else { x.shadowColor = 'rgba(0,0,0,.25)'; x.shadowBlur = 18 * SCALE; x.shadowOffsetY = 5 * SCALE; x.fillStyle = 'rgba(255,255,255,.22)'; }
  rr(x, R.X, R.Y, w, h, h / 2); x.fill(); x.shadowColor = 'transparent';
  const hl = x.createLinearGradient(0, R.Y, 0, R.Y + h); hl.addColorStop(0, 'rgba(255,255,255,.55)'); hl.addColorStop(.5, 'rgba(255,255,255,0)'); x.lineWidth = 1.5; x.strokeStyle = hl; rr(x, R.X + .75, R.Y + .75, w - 1.5, h - 1.5, h / 2); x.stroke();
  const tc = style === 'acc' || style === 'white' ? SP.ink : '#FFFFFF';
  if (ic) ico(x, o.icon, R.X + size * .65 + ic / 2, 0, ic, style === 'dark' || style === 'glass' ? SP.acc : tc);
  x.fillStyle = tc; x.fillText(label, R.X + size * .65 + (ic ? ic + size * .35 : 0), size * .36);
  x.restore(); return w;
}

// ---------- glass, gloss ----------
const [gC, gX] = (() => { const c = document.createElement('canvas'); return [c, c.getContext('2d')]; })();
function devBox(x, R, pad) {
  const m = x.getTransform(), pts = [[R.X, R.Y], [R.X + R.w, R.Y], [R.X, R.Y + R.h], [R.X + R.w, R.Y + R.h]].map(([a, b]) => [m.a * a + m.c * b + m.e, m.b * a + m.d * b + m.f]);
  const x0 = Math.max(0, Math.floor(Math.min(...pts.map(p => p[0])) - pad)), y0 = Math.max(0, Math.floor(Math.min(...pts.map(p => p[1])) - pad));
  const x1 = Math.min(x.canvas.width, Math.ceil(Math.max(...pts.map(p => p[0])) + pad)), y1 = Math.min(x.canvas.height, Math.ceil(Math.max(...pts.map(p => p[1])) + pad));
  return { x0, y0, w: Math.max(1, x1 - x0), h: Math.max(1, y1 - y0) };
}
// frosted glass that blurs what is behind it. R = {X, Y, w, h, r}. o: dark, tint, blur, shadowA
function glassS(x, R, o = {}) {
  const rad = R.r ?? Math.min(R.h / 2, 28), blurPx = (o.blur ?? 22) * SCALE, bb = devBox(x, R, blurPx * 2.2);
  gC.width = bb.w; gC.height = bb.h; gX.clearRect(0, 0, bb.w, bb.h); gX.drawImage(x.canvas, bb.x0, bb.y0, bb.w, bb.h, 0, 0, bb.w, bb.h);
  x.save();
  x.save(); x.shadowColor = `rgba(10,14,6,${o.shadowA ?? (o.dark ? .4 : .16)})`; x.shadowBlur = (o.shadowBlur ?? 50) * SCALE; x.shadowOffsetY = (o.shadowY ?? 20) * SCALE;
  rr(x, R.X, R.Y, R.w, R.h, rad); x.fillStyle = o.dark ? '#16180F' : '#EEF0EA'; x.fill(); x.restore();
  x.save(); rr(x, R.X, R.Y, R.w, R.h, rad); x.clip();
  x.save(); x.setTransform(1, 0, 0, 1, 0, 0); x.filter = `blur(${blurPx}px) saturate(1.5) brightness(${o.dark ? .5 : 1.1})`; x.drawImage(gC, bb.x0, bb.y0); x.restore();
  const g = x.createLinearGradient(0, R.Y, 0, R.Y + R.h), tn = o.tint ?? .62;
  if (o.dark) { g.addColorStop(0, `rgba(40,44,34,${tn})`); g.addColorStop(1, `rgba(10,12,8,${tn + .1})`); } else { g.addColorStop(0, `rgba(255,255,255,${tn})`); g.addColorStop(1, `rgba(255,255,255,${tn * .7})`); }
  x.fillStyle = g; x.fillRect(R.X, R.Y, R.w, R.h);
  const sx = R.X + R.w * .2, sy = R.Y - R.h * .2, sg = x.createRadialGradient(sx, sy, 0, sx, sy, Math.max(R.w, R.h) * .8);
  sg.addColorStop(0, `rgba(255,255,255,${o.dark ? .12 : .35})`); sg.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = sg; x.fillRect(R.X, R.Y, R.w, R.h);
  x.restore();
  const rg = x.createLinearGradient(R.X, R.Y, R.X + R.w * .5, R.Y + R.h * 1.3); rg.addColorStop(0, `rgba(255,255,255,${o.dark ? .35 : .95})`); rg.addColorStop(.5, `rgba(255,255,255,${o.dark ? .06 : .25})`); rg.addColorStop(1, `rgba(255,255,255,${o.dark ? .18 : .7})`);
  rr(x, R.X + .8, R.Y + .8, R.w - 1.6, R.h - 1.6, Math.max(0, rad - .8)); x.lineWidth = 1.6; x.strokeStyle = rg; x.stroke();
  rr(x, R.X, R.Y, R.w, R.h, rad); x.lineWidth = 1; x.strokeStyle = o.dark ? 'rgba(255,255,255,.07)' : 'rgba(20,30,10,.08)'; x.stroke();
  x.restore();
}
// pop-in wrapper: spring scale + blur + rise, drift after landing; fn draws around (0,0)
function popS(x, t, t0, cx, cy, fn, o = {}) {
  if (t < t0) return; const p = clamp((t - t0) / (o.d ?? .6)), e = backOut(p), ex = outP(t, o.t1, o.outD ?? .3); if (ex >= 1) return;
  const [ddx, ddy] = o.drift === false ? [0, 0] : drift(t, cx * .011 + cy * .007, o.float ?? 3);
  x.save(); x.globalAlpha *= clamp(p * 2.8) * (1 - ex); const bl = Math.max(0, 1 - p * 2.4) * (o.blur ?? 14) + ex * 14; if (bl > .3) x.filter = `blur(${(bl * SCALE).toFixed(1)}px)`;
  const s = lerp(o.s0 ?? .7, 1, e) * lerp(1, o.sOut ?? 1.06, ex); x.translate(cx + ddx, cy + ddy + (1 - Math.min(1, e)) * (o.rise ?? 40) - ex * 10); x.rotate((o.rot ?? 0) * Math.PI / 180); x.scale(s, s);
  x.filter = 'none'; if (bl > .3) x.filter = `blur(${(bl * SCALE).toFixed(1)}px)`;
  fn(x, p); x.restore();
}
// a glossy 3D disc (the reels' lime button): radial body, bevel rim, specular, soft accent glow, thin outer ring
function glossDisc(x, cx, cy, r, t, o = {}) {
  x.save();
  if (o.ring !== false) { const rp = 1.42 + Math.sin(t * 1.6) * .03; x.beginPath(); x.arc(cx, cy, r * rp, 0, 6.283); x.lineWidth = 2.2; x.strokeStyle = `rgba(${SP.glow},.75)`; x.stroke(); }
  x.shadowColor = `rgba(${SP.glow},.55)`; x.shadowBlur = r * .7 * SCALE; x.shadowOffsetY = r * .12 * SCALE;
  const g = x.createRadialGradient(cx - r * .35, cy - r * .45, r * .1, cx, cy, r * 1.05); g.addColorStop(0, SP.hot); g.addColorStop(.35, SP.acc); g.addColorStop(.85, SP.deep); g.addColorStop(1, SP.deep);
  x.beginPath(); x.arc(cx, cy, r, 0, 6.283); x.fillStyle = g; x.fill(); x.shadowColor = 'transparent';
  const ig = x.createRadialGradient(cx + r * .15, cy + r * .2, r * .2, cx, cy, r * .78); ig.addColorStop(0, 'rgba(255,255,255,0)'); ig.addColorStop(.8, 'rgba(255,255,255,0)'); ig.addColorStop(.92, 'rgba(255,255,255,.35)'); ig.addColorStop(1, 'rgba(60,90,0,.25)');
  x.beginPath(); x.arc(cx, cy, r * .8, 0, 6.283); x.fillStyle = ig; x.fill();
  x.beginPath(); x.ellipse(cx - r * .2, cy - r * .5, r * .5, r * .22, -.35, 0, 6.283); const sg = x.createLinearGradient(0, cy - r * .72, 0, cy - r * .28); sg.addColorStop(0, 'rgba(255,255,255,.85)'); sg.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = sg; x.fill();
  x.restore();
}
// a glossy pill button (accent) with a label; o.dark → the "done" state
function glossPill(x, R, label, o = {}) {
  x.save(); const rad = R.h / 2;
  x.shadowColor = o.dark ? 'rgba(0,0,0,.4)' : `rgba(${SP.glow},.6)`; x.shadowBlur = R.h * .6 * SCALE; x.shadowOffsetY = R.h * .12 * SCALE;
  const g = x.createLinearGradient(0, R.Y, 0, R.Y + R.h); if (o.dark) { g.addColorStop(0, '#3a3d33'); g.addColorStop(1, '#14160f'); } else { g.addColorStop(0, SP.hot); g.addColorStop(.4, SP.acc); g.addColorStop(1, SP.deep); }
  rr(x, R.X, R.Y, R.w, R.h, rad); x.fillStyle = g; x.fill(); x.shadowColor = 'transparent';
  const hg = x.createLinearGradient(0, R.Y, 0, R.Y + R.h * .5); hg.addColorStop(0, 'rgba(255,255,255,.6)'); hg.addColorStop(1, 'rgba(255,255,255,0)'); rr(x, R.X + 6, R.Y + 4, R.w - 12, R.h * .45, R.h * .25); x.fillStyle = hg; x.fill();
  fnt(x, 'sans', o.size ?? R.h * .36, 700); const tw = x.measureText(label).width, icw = o.icon ? R.h * .5 : 0, tot = tw + (icw ? icw + 12 : 0), X0 = R.X + R.w / 2 - tot / 2;
  if (o.icon) ico(x, o.icon, X0 + icw / 2, R.Y + R.h / 2, icw, o.dark ? SP.acc : SP.ink);
  x.fillStyle = o.dark ? '#FFFFFF' : SP.ink; x.fillText(label, X0 + (icw ? icw + 12 : 0), R.Y + R.h / 2 + (o.size ?? R.h * .36) * .36); x.restore();
}

// ---------- backgrounds ----------
// off-white canvas, faint grid, soft window-light shadows sliding slowly 
function canvasW(x, t, o = {}) {
  x.fillStyle = o.bg ?? '#F2F3EE'; x.fillRect(0, 0, W, H);
  if (o.grid !== false) { x.save(); x.strokeStyle = 'rgba(30,40,20,.045)'; x.lineWidth = 1; x.beginPath(); for (let a = 0; a <= W; a += 80) { x.moveTo(a + .5, 0); x.lineTo(a + .5, H); } for (let b = 0; b <= H; b += 80) { x.moveTo(0, b + .5); x.lineTo(W, b + .5); } x.stroke(); x.restore(); }
  if (o.gobo !== false) { x.save(); x.globalCompositeOperation = 'multiply'; x.filter = `blur(${(38 * SCALE).toFixed(0)}px)`; x.fillStyle = 'rgba(150,155,140,.22)'; x.translate(W * .62 + t * 6, -80); x.rotate(.42);
    for (let k = 0; k < 4; k++) { x.fillRect(k * 210, -200, 46, 1700); } x.fillRect(-200, 520, 1200, 40); x.restore(); }
  const v = x.createRadialGradient(W / 2, H / 2, H * .3, W / 2, H / 2, W * .75); v.addColorStop(0, 'rgba(255,255,255,0)'); v.addColorStop(1, 'rgba(120,125,110,.16)'); x.fillStyle = v; x.fillRect(0, 0, W, H);
}
// accent gradient with soft diagonal light streaks 
function canvasA(x, t) {
  const g = x.createLinearGradient(0, 0, W, H); g.addColorStop(0, SP.bgA); g.addColorStop(.55, SP.acc); g.addColorStop(1, SP.bgB); x.fillStyle = g; x.fillRect(0, 0, W, H);
  x.save(); x.globalCompositeOperation = 'screen'; x.filter = `blur(${(60 * SCALE).toFixed(0)}px)`;
  [[-.2, .5, 220], [.25, .35, 140], [.6, .6, 260]].forEach(([k, a, bw], i) => { x.save(); x.translate(W * (k + .4) + Math.sin(t * .3 + i) * 60, H / 2); x.rotate(-.75); x.fillStyle = `rgba(255,255,255,${a})`; x.fillRect(-bw / 2, -1400, bw, 2800); x.restore(); });
  x.restore();
  x.save(); x.globalCompositeOperation = 'multiply'; const d = x.createRadialGradient(W * .9, H * 1.1, 0, W * .9, H * 1.1, W * .8); d.addColorStop(0, 'rgba(60,110,10,.55)'); d.addColorStop(1, 'rgba(60,110,10,0)'); x.fillStyle = d; x.fillRect(0, 0, W, H); x.restore();
}
// dark UI canvas 
function canvasD(x, t) {
  x.fillStyle = '#0D0F0B'; x.fillRect(0, 0, W, H);
  const g = x.createRadialGradient(W * .5, H * 1.15, 0, W * .5, H * 1.15, W * .7); g.addColorStop(0, `rgba(${SP.glow},.22)`); g.addColorStop(1, `rgba(${SP.glow},0)`); x.fillStyle = g; x.fillRect(0, 0, W, H);
  x.save(); x.strokeStyle = 'rgba(255,255,255,.05)'; x.lineWidth = 1.5; for (let k = 0; k < 6; k++) { rr(x, 80 + k * 300, -60 + (k % 2) * 90, 260, 1300, 40); x.stroke(); } x.restore();
}

// a soft dark shade on one side of the footage so white type reads on the bright wood strips (no white washes)
function sideShade(x, side = 'left', a = .42, t = 0, t0 = 0) {
  const k = clamp((t - t0) / .4) * a; if (k <= 0) return; const g = side === 'left' ? x.createLinearGradient(0, 0, W * .51, 0) : side === 'right' ? x.createLinearGradient(W, 0, W * .49, 0) : x.createLinearGradient(0, H, 0, H * .52);
  g.addColorStop(0, `rgba(8,5,3,${k})`); g.addColorStop(.55, `rgba(8,5,3,${k * .55})`); g.addColorStop(1, 'rgba(8,5,3,0)'); x.fillStyle = g; x.fillRect(0, 0, W, H);
}
// ---------- footage helpers ----------
async function footS(x, clip, t, o = {}) {
  const F = await img(frameSrc(clip, t)); if (!F) return; x.save();
  const z = o.push ?? 1; x.translate(W / 2, H / 2); x.scale(z, z); x.translate(-W / 2, -H / 2);
  if ((o.blur ?? 0) > .3) x.filter = `blur(${(o.blur * SCALE).toFixed(1)}px)`; x.drawImage(F, 0, 0, W, H); x.restore();
  if (o.dark) { x.save(); x.fillStyle = `rgba(0,0,0,${o.dark})`; x.fillRect(0, 0, W, H); x.restore(); }
}
// the speaker's matte as a solid shape on an offscreen canvas (device size)
const [mC, mX] = makeBuf(), [oC, oX] = makeBuf(), [hC, hX] = makeBuf();
async function matteShape(clip, t, col) {
  const M = await img(matteSrc(clip, t)); if (!M) return null;
  mX.setTransform(1, 0, 0, 1, 0, 0); mX.globalCompositeOperation = 'source-over'; mX.clearRect(0, 0, mC.width, mC.height); mX.drawImage(M, 0, 0, mC.width, mC.height);
  mX.globalCompositeOperation = 'source-in'; mX.fillStyle = col; mX.fillRect(0, 0, mC.width, mC.height); mX.globalCompositeOperation = 'source-over'; return mC;
}
// a thin white outline with vector anchor dots along the speaker's silhouette (a 'selected in a design tool' moment)
async function anchorOutline(x, clip, t, a, o = {}) {
  if (a <= 0) return; const S = await matteShape(clip, t, '#FFFFFF'); if (!S) return; const r = 1.6 * SCALE;
  oX.setTransform(1, 0, 0, 1, 0, 0); oX.globalCompositeOperation = 'source-over'; oX.clearRect(0, 0, oC.width, oC.height);
  for (let k = 0; k < 8; k++) { const q = k / 8 * 6.283; oX.drawImage(S, Math.cos(q) * r, Math.sin(q) * r); } oX.globalCompositeOperation = 'destination-out'; oX.drawImage(S, 0, 0); oX.globalCompositeOperation = 'source-over';
  x.save(); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = a * .9; x.drawImage(oC, 0, 0); x.restore();
  // anchor dots: scan the low-res matte for left/right edges every 46 px
  const M = await img(matteSrc(clip, t)); if (!M) return; const sw = 192, sh = 108; gC.width = sw; gC.height = sh; gX.clearRect(0, 0, sw, sh); gX.drawImage(M, 0, 0, sw, sh);
  const d = gX.getImageData(0, 0, sw, sh).data, A = i => d[i * 4 + 3] || d[i * 4]; x.save(); x.globalAlpha = a;
  for (let yy = 4; yy < sh - 2; yy += 5) { let L = -1, Rr = -1; for (let xx = 0; xx < sw; xx++) if (A(yy * sw + xx) > 128) { if (L < 0) L = xx; Rr = xx; } if (L < 0 || o.maxY && yy * 10 > o.maxY) continue;
    [L, Rr].forEach(xx => { const px = xx * 10 + (xx === L ? 0 : 10), py = yy * 10; x.fillStyle = '#FFFFFF'; x.fillRect(px - 4, py - 4, 8, 8); x.strokeStyle = 'rgba(0,0,0,.35)'; x.lineWidth = 1; x.strokeRect(px - 4, py - 4, 8, 8); }); }
  x.restore();
}
// a faint grid on the wall BEHIND the speaker, drawing out from near the head, with lit accent squares that switch on at times.
// Draw it, then person(x, clip, t) on top, so the grid never crosses the face. lit = [[col, row, t], …]
function bgGrid(x, t, t0, o = {}) {
  if (t < t0) return; const ex = outP(t, o.t1, .4); if (ex >= 1) return;
  const cell = o.cell ?? 120, p = clamp((t - t0) / (o.dur ?? 1)), cx = o.cx ?? W / 2, cy = o.cy ?? H * .24; x.save(); x.globalAlpha = 1 - ex; x.lineWidth = 1.2;
  for (let X = 0; X <= W; X += cell) { const a = clamp(p * 1.6 - Math.abs(X - cx) / 1100) * (o.lineA ?? .16); if (a <= 0) continue; x.strokeStyle = `rgba(255,255,255,${a.toFixed(3)})`; x.beginPath(); x.moveTo(X + .5, 0); x.lineTo(X + .5, H); x.stroke(); }
  for (let Y = 0; Y <= H; Y += cell) { const a = clamp(p * 1.6 - Math.abs(Y - cy) / 800) * (o.lineA ?? .16); if (a <= 0) continue; x.strokeStyle = `rgba(255,255,255,${a.toFixed(3)})`; x.beginPath(); x.moveTo(0, Y + .5); x.lineTo(W, Y + .5); x.stroke(); }
  (o.lit ?? []).forEach(([c, r, tl], i) => { if (t < tl) return; const q = easeOut(clamp((t - tl) / .35)), fl = .85 + .15 * Math.sin(t * 5 + i * 1.7), X = c * cell, Y = r * cell;
    x.save(); x.globalAlpha *= q * fl; x.shadowColor = `rgba(${SP.glow},.7)`; x.shadowBlur = 40 * SCALE;
    const g = x.createRadialGradient(X + cell / 2, Y + cell / 2, 4, X + cell / 2, Y + cell / 2, cell * .75); g.addColorStop(0, `rgba(${SP.glow},.42)`); g.addColorStop(1, `rgba(${SP.glow},.14)`);
    x.fillStyle = g; x.fillRect(X + 1, Y + 1, cell - 2, cell - 2); x.shadowBlur = 0; x.strokeStyle = `rgba(${SP.glow},.75)`; x.lineWidth = 1.5; x.strokeRect(X + 1.5, Y + 1.5, cell - 3, cell - 3); x.restore(); });
  x.restore();
}
// long thin guide lines crossing at a point with a small diamond 
function guideCross(x, cx, cy, t, t0, o = {}) {
  if (t < t0) return; const ex = outP(t, o.t1); if (ex >= 1) return; const p = expoOut(clamp((t - t0) / .6));
  x.save(); x.globalAlpha = (1 - ex) * (o.a ?? .55); x.strokeStyle = '#FFFFFF'; x.lineWidth = 1.2; x.beginPath();
  x.moveTo(cx - 1400 * p, cy); x.lineTo(cx + 1400 * p, cy); x.moveTo(cx, cy - 900 * p); x.lineTo(cx, cy + 900 * p); x.stroke();
  x.globalAlpha = 1 - ex; x.fillStyle = '#FFFFFF'; x.translate(cx, cy); x.rotate(Math.PI / 4); x.fillRect(-5, -5, 10, 10); x.restore();
}
// "+" marks at the corners of a zone, with faint dashed lines 
function plusMarks(x, R, t, t0, o = {}) {
  if (t < t0) return; const ex = outP(t, o.t1); if (ex >= 1) return; const p = expoOut(clamp((t - t0) / .5)); x.save(); x.globalAlpha = p * (1 - ex) * .8; x.strokeStyle = '#FFFFFF'; x.lineWidth = 1.6;
  [[R.X, R.Y], [R.X + R.w, R.Y], [R.X, R.Y + R.h], [R.X + R.w, R.Y + R.h]].forEach(([a, b]) => { x.beginPath(); x.moveTo(a - 9, b); x.lineTo(a + 9, b); x.moveTo(a, b - 9); x.lineTo(a, b + 9); x.stroke(); });
  x.globalAlpha *= .35; x.setLineDash([4, 8]); x.beginPath(); x.moveTo(R.X - 200 * p, R.Y); x.lineTo(R.X + R.w + 200 * p, R.Y); x.moveTo(R.X - 200 * p, R.Y + R.h); x.lineTo(R.X + R.w + 200 * p, R.Y + R.h); x.stroke(); x.restore();
}

// ---------- transitions ----------
// white bloom grows from a point and covers A, then B appears under a fading white 
function bloomT(x, A, Bc, p, cx = W / 2, cy = H / 2) {
  if (p < .55) { const q = easeIn(p / .55), r = q * Math.hypot(W, H) * 1.05; x.drawImage(A, 0, 0, W, H);
    const g = x.createRadialGradient(cx, cy, Math.max(0, r * .55), cx, cy, r + 60); g.addColorStop(0, 'rgba(255,255,255,1)'); g.addColorStop(.75, 'rgba(255,255,255,.85)'); g.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = g; x.fillRect(0, 0, W, H); }
  else { const q = easeOut((p - .55) / .45); x.save(); x.filter = `blur(${((1 - q) * 18 * SCALE).toFixed(1)}px)`; x.drawImage(Bc, 0, 0, W, H); x.restore(); x.fillStyle = `rgba(255,255,255,${1 - q})`; x.fillRect(0, 0, W, H); }
}
// blur cross-dissolve with a small push (the reels' default cut)
function blurT(x, A, Bc, p) {
  const e = easeInOut(p);
  x.save(); x.filter = `blur(${(e * 22 * SCALE).toFixed(1)}px)`; const sa = lerp(1, 1.08, e); x.translate(W / 2, H / 2); x.scale(sa, sa); x.translate(-W / 2, -H / 2); x.drawImage(A, 0, 0, W, H); x.restore();
  x.save(); x.globalAlpha = clamp(e * 1.5); x.filter = `blur(${((1 - e) * 22 * SCALE).toFixed(1)}px)`; const sb = lerp(.95, 1, e); x.translate(W / 2, H / 2); x.scale(sb, sb); x.translate(-W / 2, -H / 2); x.drawImage(Bc, 0, 0, W, H); x.restore();
}
// an accent flash frame between two shots 
function flashT(x, A, Bc, p) { x.drawImage(p < .5 ? A : Bc, 0, 0, W, H); const a = Math.sin(p * Math.PI); x.fillStyle = SP.acc; x.globalAlpha = clamp(a * 1.3); x.fillRect(0, 0, W, H); x.globalAlpha = 1; }

// the avatar in a lime glossy ring (Telegram card, link pill); badge → a small lime Telegram plane at the corner
function avatarRing(x, cx, cy, r, o = {}) {
  x.save(); x.shadowColor = `rgba(${SP.glow},.6)`; x.shadowBlur = r * .5 * SCALE; x.beginPath(); x.arc(cx, cy, r + 4, 0, 6.283);
  const g = x.createLinearGradient(0, cy - r, 0, cy + r); g.addColorStop(0, SP.hot); g.addColorStop(.5, SP.acc); g.addColorStop(1, SP.deep); x.fillStyle = g; x.fill(); x.restore();
  faceDot(x, cx, cy, r);
  if (o.badge) { const bx = cx + r * .72, by = cy + r * .72, br = r * .34; x.save(); x.shadowColor = 'rgba(0,0,0,.25)'; x.shadowBlur = 6 * SCALE; x.beginPath(); x.arc(bx, by, br, 0, 6.283); x.fillStyle = SP.acc; x.fill(); x.restore();
    x.save(); x.beginPath(); x.arc(bx, by, br, 0, 6.283); x.lineWidth = 2; x.strokeStyle = '#FFFFFF'; x.stroke(); x.restore(); ico(x, 'plane', bx - 1, by + 1, br * 1.3, SP.ink); }
}
// ---------- the creator's avatar (use their real photo — never a frame grab or a generated face) ----------
let FACE_IMG = null; READY.push(img(window.AVATAR || 'img/avatar.png').then(i => FACE_IMG = i));
function faceDot(x, cx, cy, r) {
  if (!FACE_IMG) return; x.save(); x.beginPath(); x.arc(cx, cy, r, 0, 6.283); x.clip(); x.drawImage(FACE_IMG, cx - r, cy - r, 2 * r, 2 * r); x.restore();
  x.save(); x.beginPath(); x.arc(cx, cy, r, 0, 6.283); x.lineWidth = 2; x.strokeStyle = 'rgba(255,255,255,.8)'; x.stroke(); x.restore();
}

// ---------- UI pieces ----------
// typed text with an accent tail on the newest letters and a thin caret
function typeS(x, s, X, Y, t, t0, cps, o = {}) {
  if (t < t0) return 0; const n = Math.min(s.length, Math.floor((t - t0) * cps)), size = o.size ?? 30; x.save(); fnt(x, o.kind ?? 'sans', size, o.w ?? 560);
  const tail = o.tail ?? 4; let cx = X;
  for (let i = 0; i < n; i++) { const ch = s[i], k = n - 1 - i; x.fillStyle = (k < tail && n < s.length) ? (o.tailCol ?? SP.deep) : (o.col ?? SP.ink); x.globalAlpha = k < tail && n < s.length ? lerp(1, .55, k / tail) : 1; x.fillText(ch, cx, Y); cx += x.measureText(ch).width; }
  x.globalAlpha = 1; if (o.caret !== false && (n < s.length || Math.floor(t * 2.2) % 2 === 0)) { x.fillStyle = o.caretCol ?? SP.deep; x.fillRect(cx + 3, Y - size * .8, 2.5, size * .95); }
  x.restore(); return cx - X;
}
// rolling list (blurred neighbours, bold active item with a selection box)
function rollS(x, items, X, Y, t, t0, step, stop, o = {}) {
  if (t < t0 - .2) return; const fadeIn = clamp((t - (t0 - .2)) / .3) * (1 - outP(t, o.t1)), gap = o.gap ?? 78;
  const k = clamp(Math.floor((t - t0) / step), 0, stop), sp = clamp((t - (t0 + k * step)) / .26), pos = Math.min(stop, k + (k < stop ? expoOut(sp) : 0)), vel = k < stop ? Math.sin(Math.PI * sp) : 0;
  x.save(); x.globalAlpha = fadeIn * .55; const bg = x.createRadialGradient(X + 200, Y, 10, X + 200, Y, 460); bg.addColorStop(0, 'rgba(10,8,6,.9)'); bg.addColorStop(1, 'rgba(10,8,6,0)'); x.fillStyle = bg; x.fillRect(X - 300, Y - 480, 1100, 960); x.restore();
  x.save(); x.translate(X, Y); x.rotate((o.tilt ?? -4) * Math.PI / 180); x.textBaseline = 'middle';
  items.forEach((s, i) => { const d = i - pos, ad = Math.abs(d); if (ad > 3.6) return; const near = clamp(1 - ad), size = lerp(44, 66, near);
    x.save(); x.globalAlpha = clamp(1 - ad * .3) * fadeIn; fnt(x, near > .5 ? 'sans' : 'sans', size, Math.round(lerp(450, 720, near))); x.textBaseline = 'middle';
    const bl = (ad * 2.6 + vel * 4 * (1 - near * .5)) * SCALE; if (bl > .3) x.filter = `blur(${bl.toFixed(1)}px)`;
    if (near > .6) { x.shadowColor = 'rgba(255,255,255,.35)'; x.shadowBlur = 14 * SCALE; } x.fillStyle = '#FFFFFF'; x.fillText(s, 0, d * gap); x.restore(); });
  // selection box around the active item
  fnt(x, 'sans', 66, 720); const aw = x.measureText(items[Math.round(pos)] ?? '').width; x.globalAlpha = fadeIn; x.strokeStyle = SP.acc; x.lineWidth = 2; const bx = -16, by = -46, bw = aw + 32, bh = 92; x.strokeRect(bx, by, bw, bh);
  [[bx, by], [bx + bw, by], [bx, by + bh], [bx + bw, by + bh]].forEach(([a, b]) => { x.fillStyle = '#fff'; x.fillRect(a - 5, b - 5, 10, 10); x.strokeRect(a - 5, b - 5, 10, 10); });
  x.restore();
}
// a chat inside a frosted card: msgs [{ side 'r'|'l'|'day', text, t, typing:[t0,t1], time }]
function chatS(x, R, head, msgs, t, t0, o = {}) {
  popS(x, t, t0, R.X + R.w / 2, R.Y + R.h / 2, (g) => {
    const X0 = -R.w / 2, Y0 = -R.h / 2; glassS(x, { X: X0, Y: Y0, w: R.w, h: R.h, r: 34 }, { tint: .78 });
    x.fillStyle = '#2A2D25'; x.beginPath(); x.arc(X0 + 70, Y0 + 62, 28, 0, 6.283); x.fill(); x.fillStyle = '#C9CCC2'; x.beginPath(); x.arc(X0 + 70, Y0 + 55, 10, 0, 6.283); x.fill(); x.beginPath(); x.ellipse(X0 + 70, Y0 + 80, 17, 11, 0, Math.PI, 0); x.fill();
    fnt(x, 'sans', 28, 700); x.fillStyle = SP.ink; x.fillText(head[0], X0 + 114, Y0 + 58); fnt(x, 'sans', 19, 500); x.fillStyle = '#8B8E84'; x.fillText(head[1], X0 + 114, Y0 + 84);
    x.fillStyle = 'rgba(20,30,10,.08)'; x.fillRect(X0 + 24, Y0 + 116, R.w - 48, 1.5);
    let y = Y0 + 146; const fs = 27, padX = 22;
    msgs.forEach(m => {
      if (m.side === 'day') { if (t < m.t) return; x.save(); x.globalAlpha *= clamp((t - m.t) / .15); fnt(x, 'sans', 17, 600); x.fillStyle = '#9A9D93'; x.textAlign = 'center'; x.fillText(m.text, 0, y + 20); x.restore(); y += 42; return; }
      const typing = m.typing && t >= m.typing[0] && t < m.t; if (t < (m.typing ? m.typing[0] : m.t)) return;
      fnt(x, 'sans', fs, 600); const tw = typing ? 64 : x.measureText(m.text).width, bw = tw + padX * 2, bh = fs + 30, bx = m.side === 'r' ? R.w / 2 - 28 - bw : X0 + 28;
      const q = typing ? 1 : backOut(clamp((t - m.t) / .35)), s = lerp(.6, 1, q), ox = m.side === 'r' ? bx + bw : bx;
      x.save(); x.globalAlpha *= clamp(q * 2); x.translate(ox, y + bh); x.scale(s, s); x.translate(-ox, -(y + bh));
      if (m.side === 'r') { x.shadowColor = `rgba(${SP.glow},.45)`; x.shadowBlur = 16 * SCALE; x.shadowOffsetY = 4 * SCALE; const g2 = x.createLinearGradient(0, y, 0, y + bh); g2.addColorStop(0, SP.hot); g2.addColorStop(.4, SP.acc); g2.addColorStop(1, SP.deep); x.fillStyle = g2; }
      else { x.shadowColor = 'rgba(20,30,10,.12)'; x.shadowBlur = 14 * SCALE; x.shadowOffsetY = 4 * SCALE; x.fillStyle = '#FFFFFF'; }
      rr(x, bx, y, bw, bh, 22); x.fill(); x.shadowColor = 'transparent';
      if (typing) for (let i = 0; i < 3; i++) { const b = .5 + .5 * Math.sin(t * 10 - i * .9); x.fillStyle = `rgba(30,34,24,${.25 + .5 * b})`; x.beginPath(); x.arc(bx + padX + 10 + i * 21, y + bh / 2 - b * 3, 6, 0, 6.283); x.fill(); }
      else { x.fillStyle = SP.ink; x.fillText(m.text, bx + padX, y + bh / 2 + fs * .36); }
      if (m.time && !typing) { fnt(x, 'sans', 15, 500); x.fillStyle = '#9A9D93'; x.textAlign = m.side === 'r' ? 'right' : 'left'; x.fillText(m.time, m.side === 'r' ? bx + bw - 4 : bx + 4, y + bh + 20); }
      x.restore(); y += bh + (m.time ? 36 : 16);
    });
  }, { s0: .9, rise: 60 });
}
// a video editor panel: the creator's own clip in a rounded player with an accent rim, transport, a clip track that splits at cuts, playhead, time pill
async function editorS(x, R, clip, tClip, t, t0, cuts, o = {}) {
  if (t < t0) return; const F = await img(frameSrc(clip, tClip));
  popS(x, t, t0, R.X + R.w / 2, R.Y + R.h / 2, (g) => {
    const X0 = -R.w / 2, Y0 = -R.h / 2; glassS(x, { X: X0, Y: Y0, w: R.w, h: R.h, r: 30 }, { tint: .72 });
    const P = { X: X0 + 28, Y: Y0 + 28, w: R.w - 56, h: (R.w - 56) * 9 / 16 * .86 };
    x.save(); x.shadowColor = `rgba(${SP.glow},.5)`; x.shadowBlur = 18 * SCALE; rr(x, P.X - 3, P.Y - 3, P.w + 6, P.h + 6, 20); x.fillStyle = SP.acc; x.fill(); x.restore();
    x.save(); rr(x, P.X, P.Y, P.w, P.h, 17); x.clip(); if (F) { const k = F.naturalWidth / W, ch = W * P.h / P.w; x.drawImage(F, 0, (H - ch) / 2 * k * .6, W * k, ch * k, P.X, P.Y, P.w, P.h); } x.restore();
    const ty = P.Y + P.h + 34; ['prev', 'play', 'next'].forEach((n, i) => { const cx = X0 + R.w / 2 + (i - 1) * 44; x.save(); x.fillStyle = i === 1 ? SP.deep : '#7C8074'; x.strokeStyle = '#7C8074'; x.lineWidth = 2.4;
      if (i === 1) { x.beginPath(); x.moveTo(cx - 7, ty - 10); x.lineTo(cx + 10, ty); x.lineTo(cx - 7, ty + 10); x.closePath(); x.fill(); } else { const d = i ? 1 : -1; x.beginPath(); x.moveTo(cx - 6 * d, ty - 9); x.lineTo(cx + 6 * d, ty); x.lineTo(cx - 6 * d, ty + 9); x.closePath(); x.stroke(); x.fillRect(cx + 8 * d - 1, ty - 9, 2.4, 18); } x.restore(); });
    // clip track
    const TX = X0 + 28, TW = R.w - 56, TY = ty + 34, TH = 46, frac = clamp((t - t0) / (o.dur ?? 1.6));
    const pts = [0, ...cuts.filter(c => t >= c[1]).map(c => c[0]).sort((a, b) => a - b), 1];
    for (let i = 0; i < pts.length - 1; i++) { const a0 = TX + TW * pts[i] + (i ? 5 : 0), a1 = TX + TW * pts[i + 1] - (i < pts.length - 2 ? 5 : 0);
      x.save(); const g2 = x.createLinearGradient(0, TY, 0, TY + TH); g2.addColorStop(0, SP.hot); g2.addColorStop(.45, SP.acc); g2.addColorStop(1, SP.deep); x.fillStyle = g2; rr(x, a0, TY, Math.max(4, a1 - a0), TH, 10); x.fill();
      x.fillStyle = 'rgba(20,40,0,.18)'; for (let k = a0 + 10; k < a1 - 6; k += 7) { const hh = 6 + Math.abs(Math.sin(k * .13) * 14); x.fillRect(k, TY + TH / 2 - hh / 2, 3, hh); } x.restore(); }
    cuts.forEach(([f, tc]) => { if (t < tc) return; const q = clamp((t - tc) / .25), cx = TX + TW * f; x.save(); x.globalAlpha *= 1; x.fillStyle = '#FFFFFF'; x.beginPath(); x.arc(cx, TY + TH / 2, 12 * backOut(q), 0, 6.283); x.fill(); ico(x, 'plus', cx, TY + TH / 2, 16 * backOut(q), SP.ink); ringS(x, cx, TY + TH / 2, 14, t, tc, SP.deep); x.restore(); });
    // ruler + playhead + time pill
    x.fillStyle = 'rgba(30,40,20,.25)'; for (let i = 0; i <= 48; i++) x.fillRect(TX + TW * i / 48, TY + TH + 14, 1.2, i % 4 ? 5 : 10);
    const ph = TX + TW * (o.ph0 ?? .08 + .84 * easeInOut(frac)); x.fillStyle = SP.deep; x.fillRect(ph - 1.5, TY - 10, 3, TH + 34);
    const fr = Math.floor(75 + frac * 160), tm = `00:${String(Math.floor(fr / 25)).padStart(2, '0')}:${String(fr % 25).padStart(2, '0')}`; fnt(x, 'sans', 16, 650); const tw = x.measureText(tm).width;
    x.fillStyle = SP.acc; rr(x, ph - tw / 2 - 12, TY + TH + 30, tw + 24, 28, 14); x.fill(); x.fillStyle = SP.ink; x.fillText(tm, ph - tw / 2, TY + TH + 49.5);
  }, { s0: .88, rise: 50 });
}

// ---------- more moves from the reference style ----------
// a one-word subtitle pill that follows the voice (word = what is being said right now); the pill tweens its width.
// words = [[word, t], …]  (t from the transcript word timings)
function wordPill(x, words, cx, cy, t, o = {}) {
  const i = words.findLastIndex(w => t >= w[1]); if (i < 0) return; const ex = outP(t, o.t1); if (ex >= 1) return;
  const size = o.size ?? 34; x.save(); fnt(x, 'sans', size, 650);
  const wOf = k => x.measureText(words[k][0]).width + size * 1.9 + 16, h = size * 1.75;
  const p = easeOut(clamp((t - words[i][1]) / .14)), w = lerp(i > 0 ? wOf(i - 1) : wOf(i) * .5, wOf(i), p), [dx, dy] = drift(t, 3, 2);
  x.globalAlpha *= clamp((t - words[0][1]) / .15) * (1 - ex); x.translate(cx + dx, cy + dy);
  x.shadowColor = `rgba(${SP.glow},.45)`; x.shadowBlur = 22 * SCALE; x.shadowOffsetY = 5 * SCALE;
  const g = x.createLinearGradient(0, -h / 2, 0, h / 2); g.addColorStop(0, SP.hot); g.addColorStop(.4, SP.acc); g.addColorStop(1, SP.deep);
  x.fillStyle = g; rr(x, -w / 2, -h / 2, w, h, 10); x.fill(); x.shadowColor = 'transparent';
  x.fillStyle = SP.ink; x.beginPath(); x.arc(-w / 2 + size * .8, 0, size * .2, 0, 6.283); x.fill();
  if (p < 1) x.filter = `blur(${((1 - p) * 6 * SCALE).toFixed(1)}px)`; x.globalAlpha *= clamp(p * 2);
  x.fillStyle = SP.ink; x.fillText(words[i][0], -w / 2 + size * 1.45, size * .36); x.restore();
}
// square brackets that close in around a word or a line (emphasis). R = the text's box {X, Y, w, h}
function brackets(x, R, t, t0, o = {}) {
  if (t < t0) return; const ex = outP(t, o.t1); if (ex >= 1) return; const p = expoOut(clamp((t - t0) / .45)), gap = lerp(R.w * .3 + 40, 14, p), arm = o.arm ?? 14;
  x.save(); x.globalAlpha *= clamp(p * 2) * (1 - ex); x.strokeStyle = o.col ?? '#FFFFFF'; x.lineWidth = o.lw ?? 3; x.lineCap = 'square';
  [[R.X - gap, 1], [R.X + R.w + gap, -1]].forEach(([bx, d]) => { x.beginPath(); x.moveTo(bx + arm * d, R.Y); x.lineTo(bx, R.Y); x.lineTo(bx, R.Y + R.h); x.lineTo(bx + arm * d, R.Y + R.h); x.stroke(); });
  x.restore();
}
// an accent block that sweeps over a word and pulls away to reveal it. Draw the text only when blockShows(t, t0) is true,
// then call blockReveal on top. R = the text's box.
const blockShows = (t, t0) => t >= t0 + .17;
function blockReveal(x, R, t, t0) {
  if (t < t0) return; const p = clamp((t - t0) / .42); if (p >= 1) return;
  const a = p < .4 ? R.X : R.X + R.w * easeInOut((p - .4) / .6), b = p < .4 ? R.X + R.w * easeOut(p / .4) : R.X + R.w;
  x.save(); x.shadowColor = `rgba(${SP.glow},.6)`; x.shadowBlur = 18 * SCALE; const g = x.createLinearGradient(0, R.Y, 0, R.Y + R.h); g.addColorStop(0, SP.hot); g.addColorStop(1, SP.acc);
  x.fillStyle = g; x.fillRect(a, R.Y, Math.max(0, b - a), R.h); x.restore();
}
// small accent squares that burst from a point on a grid (pixel confetti on a hit)
function pixelBurst(x, cx, cy, t, t0, o = {}) {
  if (t < t0) return; const life = o.life ?? .75, n = o.n ?? 14, r = rand(o.seed ?? 11), cell = o.cell ?? 22;
  x.save(); for (let i = 0; i < n; i++) { const R = [r(), r(), r(), r()], ti = t0 + R[0] * .12, q = clamp((t - ti) / life); if (q <= 0 || q >= 1) continue;
    const ang = R[1] * 6.283, dist = (60 + R[2] * (o.spread ?? 260)) * easeOut(q), s = cell * (1 + Math.floor(R[3] * 2));
    const px = Math.round((cx + Math.cos(ang) * dist) / cell) * cell, py = Math.round((cy + Math.sin(ang) * dist * .7) / cell) * cell;
    x.globalAlpha = (1 - q) * (q < .1 ? q * 10 : 1); x.fillStyle = i % 3 ? SP.acc : SP.hot; x.shadowColor = `rgba(${SP.glow},.6)`; x.shadowBlur = 10 * SCALE; x.fillRect(px - s / 2, py - s / 2, s, s); }
  x.restore();
}
// circle reveal: B opens inside a growing circle from (cx, cy) — e.g. from a button the cursor just clicked
function irisT(x, A, Bc, p, cx = W / 2, cy = H / 2) {
  x.drawImage(A, 0, 0, W, H); const q = p < .4 ? easeIn(p / .4) * .12 : lerp(.12, 1, easeIn((p - .4) / .6)), r = q * Math.hypot(W, H);
  x.save(); x.beginPath(); x.arc(cx, cy, r, 0, 6.283); x.clip(); x.drawImage(Bc, 0, 0, W, H); x.restore();
  x.save(); x.beginPath(); x.arc(cx, cy, r, 0, 6.283); x.lineWidth = 26; x.strokeStyle = `rgba(${SP.glow},${(.55 * (1 - p)).toFixed(2)})`; x.filter = `blur(${(12 * SCALE).toFixed(0)}px)`; x.stroke(); x.restore();
}
// card zoom: the whole frame A shrinks into a rounded card at R that sits in scene B (dir 1), or a card at R in A grows to fill B (dir -1)
function cardZoomT(x, A, Bc, p, R, dir = 1) {
  const e = easeInOut(p), [S, T] = dir === 1 ? [A, Bc] : [Bc, A], k = dir === 1 ? e : 1 - e;
  x.drawImage(T, 0, 0, W, H);
  const X = lerp(0, R.X, k), Y = lerp(0, R.Y, k), w = lerp(W, R.w, k), h = lerp(H, R.h, k), rad = lerp(0, R.r ?? 28, k);
  x.save(); x.shadowColor = 'rgba(0,0,0,.35)'; x.shadowBlur = 40 * SCALE * k; x.shadowOffsetY = 16 * SCALE * k; rr(x, X, Y, w, h, rad); x.fillStyle = '#000'; x.fill(); x.restore();
  x.save(); rr(x, X, Y, w, h, rad); x.clip(); x.drawImage(S, X, Y, w, h); x.restore();
}
// an AI "thinking…" status: a spinning accent spark + a label + three breathing dots
function thinking(x, X, Y, t, t0, label = 'Fikrlamoqda', o = {}) {
  if (t < t0) return; const ex = outP(t, o.t1); if (ex >= 1) return; const a = clamp((t - t0) / .2) * (1 - ex), size = o.size ?? 26;
  x.save(); x.globalAlpha *= a; x.translate(X, Y); x.save(); x.rotate(t * 3); ico(x, 'spark', 0, 0, size * 1.2, o.col ?? SP.deep); x.restore();
  fnt(x, 'sans', size, 560); x.fillStyle = o.textCol ?? '#2A2D25'; x.fillText(label, size, size * .36); const lw = x.measureText(label).width;
  for (let i = 0; i < 3; i++) { const b = .5 + .5 * Math.sin(t * 7 - i * .8); x.globalAlpha = a * (.3 + .7 * b); x.beginPath(); x.arc(size * 1.4 + lw + i * size * .45, 0, size * .1, 0, 6.283); x.fillStyle = o.textCol ?? '#2A2D25'; x.fill(); }
  x.restore();
}
// a video card for the creator's own videos / lessons: real thumbnail, title, channel line, optional tag chip on cue
async function videoCard(x, src, title, sub, cx, cy, w, t, t0, o = {}) {
  if (t < t0 - .01) return; const F = await img(src), th = w * 9 / 16, h = th + 110;
  popS(x, t, t0, cx, cy, () => {
    glassS(x, { X: -w / 2, Y: -h / 2, w, h, r: 26 }, { dark: o.dark ?? true, tint: .55 });
    x.save(); rr(x, -w / 2 + 14, -h / 2 + 14, w - 28, th - 14, 16); x.clip(); if (F) x.drawImage(F, -w / 2 + 14, -h / 2 + 14, w - 28, th - 14); x.restore();
    fnt(x, 'sans', 24, 650); x.fillStyle = (o.dark ?? true) ? '#FFFFFF' : SP.ink; x.fillText(title, -w / 2 + 18, -h / 2 + th + 40);
    fnt(x, 'sans', 18, 500); x.fillStyle = '#8D9184'; x.fillText(sub, -w / 2 + 18, -h / 2 + th + 70);
  }, { rot: o.rot ?? 0, rise: 60 });
  if (o.tag && o.tagT != null) chip(x, o.tag, cx + w / 2 - 80, cy - h / 2 + 34, t, o.tagT, { icon: 'check', rot: 8, size: 24 });
}
````

### `template.html`
The starter page. It runs as is with any clip named `demo`; copy it per clip and rewrite the beats, words and shots.

````html
<!doctype html>
<html><head><meta charset="utf-8"><title>green editing · starter page</title>
<style>html,body{margin:0;background:#111}canvas{display:block}</style></head><body>
<canvas id="c"></canvas>
<script>window.AVATAR = 'img/avatar.png'; /* window.VERTICAL = true;  ← for 1080x1920 reels */</script>
<script src="engine.js"></script>
<script src="kit.js"></script>
<script>
// =====================  BEATS — seconds in the clip, from the transcript word timings. Re-time here only.  =====================
// Voice (example — replace with the creator's words and timings): endi montajyorga .15/.25 · pul 1.0 · hojati qolmadi 1.8/2.15 · chunki endi Claude 3.2/3.5/3.8 · montaj qila oladi 4.3/4.6/4.9
//   ham arzon 7.0/7.2 · ham yaxshi 7.6/7.8 · montajyor topish 8.2/8.6 · sizni uzoq kuttirmayman 10.2/10.45/10.7 · boshladik 11.2
const B = {
  w1: [.15, .25], pul: 1.0, sel: 1.3, click: 1.85, hoj: [1.8, 2.15], t1: [2.9, 3.15],
  ch: [3.2, 3.5], cl: 3.8, prompt: 3.25, think: 3.9, send: 4.15, ed: 4.2, mo: [4.3, 4.6, 4.9], t2: [6.3, 6.9],
  k: [7.0, 7.2, 7.6, 7.8, 8.2, 8.6], t3: [9.9, 10.1],
  w4: [10.2, 10.45, 10.7], grid: 10.15, bosh: 11.2, t4: [12.5, 13.1],
  cards: [13.3, 12.5, 13.5], tag: 14.0, total: 15.0,   // cards: the middle one is already in place when shot 4 shrinks into it
};
clip('demo', 350, false);                               // frames/demo/0000.jpg … (+ matte/demo/): set the real name and frame count; true if frames4k/ exists
const C = 'demo';
Object.entries(B).forEach(([k, v]) => ev(k, Array.isArray(v) ? v[0] : v)); ev('end', B.total);

// 1 · footage: focus pulls in · words fly in · a selection box grabs the key phrase, the Claude cursor strikes it out
async function s1(x, t) {
  await footS(x, C, t, { blur: lerp(16, 0, easeOut(clamp(t / .45))) });
  plusMarks(x, { X: 92, Y: 282, w: 600, h: 348 }, t, .45); if (t >= .45) await person(x, C, t);   // guides BEHIND the speaker
  sideShade(x, 'left', .45, t, .1);                                                                // readability, after the person
  lineS(x, [{ s: 'endi', t: B.w1[0], w: 300 }, { s: 'montajyorga', t: B.w1[1], w: 300 }], 120, 338, t, { size: 44 });
  const hit = clamp((t - B.hoj[1]) / .3);
  const wL = lineS(x, [{ s: 'pul', t: B.pul, w: 800, glow: true }, { s: 'to‘lash', t: B.pul + .1, kind: 'serif', col: SP.acc, glow: true, size: 118 }], 116, 500, t, { size: 112, alpha: lerp(1, .42, hit) });
  selBox(x, { X: 104, Y: 404, w: wL + 26, h: 124 }, t, B.sel, { label: 'pul to‘lash', t1: B.hoj[1] + .35 });
  if (t >= B.hoj[1]) { const p = expoOut(clamp((t - B.hoj[1]) / .35)); x.save(); x.shadowColor = `rgba(${SP.glow},.9)`; x.shadowBlur = 16 * SCALE; x.fillStyle = SP.acc; x.fillRect(110, 462, (wL + 14) * p, 6); x.restore(); }
  lineS(x, [{ s: 'hojati', t: B.hoj[0], w: 300 }, { s: 'qolmadi', t: B.hoj[1], kind: 'serif', size: 60 }], 120, 600, t, { size: 46 });
  cursorS(x, [[1.36, 820, 800], [1.76, 560, 488], [2.3, 548, 492], [2.9, 620, 560]], t, { clicks: [B.click], tag: 'Claude' });
}
// 2 · window-light canvas: a Claude prompt types, "thinking", send → the editor cuts the creator's own clip on the words
async function s2(x, t) {
  canvasW(x, t);
  lineS(x, [{ s: 'chunki', t: B.ch[0], w: 400, col: SP.ink }, { s: 'endi', t: B.ch[1], w: 400, col: SP.ink }], 150, 360, t, { size: 40 });
  scatter(x, 'Claude', 140, 500, t, B.cl, { size: 160, kind: 'serif', col: SP.ink, hotCol: SP.deep });
  lineS(x, [{ s: 'montaj', t: B.mo[0], w: 750, col: SP.ink }, { s: 'qila', t: B.mo[1], w: 400, col: SP.ink }, { s: 'oladi', t: B.mo[2], w: 400, col: SP.ink }], 150, 600, t, { size: 66 });
  popS(x, t, B.prompt, 1300, 190, () => {
    glassS(x, { X: -440, Y: -46, w: 880, h: 92, r: 46 }, { tint: .8 });
    x.save(); const g = x.createLinearGradient(0, -24, 0, 24); g.addColorStop(0, SP.hot); g.addColorStop(1, SP.deep); x.fillStyle = g; rr(x, -414, -24, 48, 48, 14); x.fill(); ico(x, 'spark', -390, 0, 26, SP.ink); x.restore();
    typeS(x, 'Videomni montaj qil: kesish, subtitr, musiqa', -346, 10, t, B.prompt + .08, 82, { size: 27 });
    glossDisc(x, 390, 0, 30, t, { ring: false }); ico(x, 'send', 390, 0, 26, SP.ink);
  }, { rise: 30 });
  thinking(x, 900, 262, t, B.think, 'Fikrlamoqda', { t1: B.ed + .2 });
  if (t >= B.send) ringS(x, 1690, 190, 30, t, B.send, SP.deep);
  await editorS(x, { X: 900, Y: 300, w: 800, h: 590 }, C, 3.0 + (t - B.ed) * .6, t, B.ed, [[.3, B.mo[0]], [.55, B.mo[1]], [.78, B.mo[2]]], { dur: 1.1 });
  chip(x, 'Kesish', 1760, 420, t, B.mo[0], { icon: 'cut', rot: 6, style: 'white' });
  chip(x, 'Subtitr', 1800, 520, t, B.mo[1], { icon: 'text', rot: -4, style: 'white' });
  chip(x, 'Effekt', 1770, 620, t, B.mo[2], { icon: 'wand', rot: 5 });
  cursorS(x, [[3.5, 1500, 420], [4.05, 1690, 196], [4.5, 1660, 240]], t, { clicks: [B.send], tag: 'Siz', tagBg: '#FFFFFF', t1: 4.7 });
}
// 3 · footage: a faint karaoke line, each word lights up as it is said (accent words in lime), guides behind the speaker
async function s3(x, t) {
  await footS(x, C, t);
  plusMarks(x, { X: 96, Y: 330, w: 560, h: 230 }, t, 6.9); await person(x, C, t);
  sideShade(x, 'left', .4, t, 6.8);
  karaoke(x, [['ham', B.k[0]], ['arzon,', B.k[1], 'acc'], ['ham', B.k[2]], ['yaxshi', B.k[3], 'acc'], ['montajyor', B.k[4]], ['topish', B.k[5]]], 120, 410, t, { size: 56, w: 620, maxW: 520, t0: 6.9 });
}
// 4 · footage: a wall grid with lit squares BEHIND the speaker · a one-word subtitle pill · a big lime word with a pixel burst and brackets
async function s4(x, t) {
  await footS(x, C, t);
  bgGrid(x, t, B.grid, { lineA: .22, lit: [[6, 0, 10.25], [10, 1, 10.5], [5, 3, 10.75], [11, 3, B.bosh], [8, 0, B.bosh + .08]] });
  guideCross(x, 600, 668, t, B.bosh - .05); await person(x, C, t);
  sideShade(x, 'left', .45, t, 10.1);
  wordPill(x, [['sizni', B.w4[0]], ['uzoq', B.w4[1]], ['kuttirmayman', B.w4[2]]], 330, 380, t, { size: 34, t1: B.bosh });
  const wb = scatter(x, 'boshladik', 112, 640, t, B.bosh, { size: 118, w: 800, col: SP.acc, glow: true, stagger: .018, dur: .45 });
  pixelBurst(x, 112 + wb / 2, 600, t, B.bosh + .1);
  brackets(x, { X: 112, Y: 545, w: wb, h: 120 }, t, B.bosh + .45);
}
// 5 · dark app screen: the creator's avatar + three of their real videos, a tag lands on each
const VIDS = [['img/video1.jpg', 'Video nomi 1'], ['img/video2.jpg', 'Video nomi 2'], ['img/video3.jpg', 'Video nomi 3']];   // the creator's REAL thumbnails + titles
const CARD = { X: 960 - 255, Y: 520 - 200, w: 510, h: 400, r: 26 };                 // where the shrinking shot 4 lands
async function s5(x, t) {
  canvasD(x, t);
  popS(x, t, 13.0, 960, 170, () => { avatarRing(x, -260, 0, 40); fnt(x, 'sans', 34, 700); x.fillStyle = '#FFFFFF'; x.fillText('Kanal nomi', -200, -4); fnt(x, 'sans', 22, 500); x.fillStyle = '#8D9184'; x.fillText('@sizning_kanalingiz', -200, 28); }, { rise: 20 });
  for (let i = 0; i < VIDS.length; i++) await videoCard(x, VIDS[i][0], VIDS[i][1], 'Kanal nomi · 12 daqiqa', 960 + (i - 1) * 560, 520, 510, t, B.cards[i], { rot: (i - 1) * 2, tag: 'BEPUL', tagT: B.tag + i * .08 });
}

const SHOTS = [
  { t0: 0, t1: B.t1[0], draw: s1 }, { t0: B.t1[1], t1: B.t2[0], draw: s2 }, { t0: B.t2[1], t1: B.t3[0], draw: s3 },
  { t0: B.t3[1], t1: B.t4[0], draw: s4 }, { t0: B.t4[1], t1: B.total + 1, draw: s5 },
];
const TRANS = [
  { t0: B.t1[0], t1: B.t1[1], a: s1, b: s2, mix: (x, A, Bc, p) => bloomT(x, A, Bc, p, 600, 500) },     // white bloom from the struck phrase
  { t0: B.t2[0], t1: B.t2[1], a: s2, b: s3, mix: (x, A, Bc, p) => irisT(x, A, Bc, p, 1690, 190) },     // circle opens from the send button
  { t0: B.t3[0], t1: B.t3[1], a: s3, b: s4, mix: (x, A, Bc, p) => blurT(x, A, Bc, p) },                // soft blur cut
  { t0: B.t4[0], t1: B.t4[1], a: s4, b: s5, mix: (x, A, Bc, p) => cardZoomT(x, A, Bc, p, CARD, 1) },   // the shot shrinks into a card
];
setup(B.total, SHOTS, TRANS);
</script></body></html>
````

### `render.mjs`
Headless Chrome → frames → ffmpeg. It needs no npm packages.

````js
// Render an animation page to stills or a video. Self-contained: it serves the page's folder itself, drives headless
// Chrome frame by frame (window.renderAt(t) on canvas #c) and pipes the frames to ffmpeg.
//
//   node render.mjs stills <page.html> <outDir> <t1> <t2> ...  [--gpu] [--root <dir>]
//   node render.mjs video  <page.html> <out.mp4> [--fps 24] [--scale 2] [--gpu] [--root <dir>] [--audio <file.wav>] [--alpha] [--query 'a=1&b=2']
//   node render.mjs events <page.html> <out.json> [--gpu]   (writes the page's window.EVENTS: [{name, t}], for sound sync)
//
//   --gpu    real GPU (needed for WebGL / 3D pages; without it headless Chrome has no WebGL2)
//   --scale  2 = 4K (3840x2160) from a 1920x1080 page that reads ?scale=
//   --root   folder to serve (default: the page's own folder; use the project root if the page loads ../ files)
//   --alpha  ProRes 4444 .mov with transparency (the page must leave its background clear)
// Needs: Node 18+, ffmpeg on PATH, Google Chrome or Chromium (set CHROME=/path if it isn't found).
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { readFileSync, writeFileSync, mkdirSync, existsSync, statSync } from 'node:fs';
import { resolve, dirname, relative, extname, join, sep } from 'node:path';
import { tmpdir } from 'node:os';
import { setTimeout as wait } from 'node:timers/promises';

const argv = process.argv.slice(2), flag = n => { const i = argv.indexOf(n); if (i < 0) return null; const v = argv[i + 1]; argv.splice(i, 2); return v; };
const bool = n => { const i = argv.indexOf(n); if (i < 0) return false; argv.splice(i, 1); return true; };
const GPU = bool('--gpu'), ALPHA = bool('--alpha'), FPS = +(flag('--fps') || 24), SCALE = +(flag('--scale') || 2), ROOT0 = flag('--root'), AUDIO = flag('--audio'), QUERY = flag('--query');
const [mode, pageArg, out, ...rest] = argv;
if (!mode || !pageArg || !out) { console.log(readFileSync(new URL(import.meta.url)).toString().split('\n').slice(0, 14).join('\n')); process.exit(1); }
const page = resolve(pageArg), ROOT = resolve(ROOT0 || dirname(page)), rel = relative(ROOT, page).split(sep).join('/');

const CHROME = process.env.CHROME || ['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Chromium.app/Contents/MacOS/Chromium',
  'C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe', '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser'].find(p => existsSync(p));
if (!CHROME) { console.error('Chrome not found: set CHROME=/path/to/chrome'); process.exit(1); }

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2', '.json': 'application/json', '.mp4': 'video/mp4', '.wav': 'audio/wav', '.glb': 'model/gltf-binary', '.gltf': 'model/gltf+json' };
const server = createServer((req, res) => {   // a tiny static server, so fonts / images / modules load like on a real site
  const p = join(ROOT, decodeURIComponent(req.url.split('?')[0]));
  if (!p.startsWith(ROOT) || !existsSync(p) || statSync(p).isDirectory()) { res.writeHead(404); return res.end(); }
  res.writeHead(200, { 'Content-Type': TYPES[extname(p).toLowerCase()] || 'application/octet-stream' }); res.end(readFileSync(p));
});
await new Promise(r => server.listen(0, '127.0.0.1', r)); const HTTP = `http://127.0.0.1:${server.address().port}`;

const port = 9300 + (process.pid % 600), prof = join(tmpdir(), `smad-chrome-${port}`);
const chrome = spawn(CHROME, ['--headless=new', ...(GPU ? ['--enable-gpu', ...(process.platform === 'darwin' ? ['--use-angle=metal'] : [])] : ['--disable-gpu']), '--hide-scrollbars',
  `--remote-debugging-port=${port}`, `--user-data-dir=${prof}`, '--window-size=1920,1080', 'about:blank'], { stdio: 'ignore' });
let tg; for (let i = 0; i < 160 && !tg; i++) { try { tg = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t => t.type === 'page'); } catch { await wait(250); } }
if (!tg) { console.error('Chrome did not start'); process.exit(1); }
const ws = new WebSocket(tg.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r); let mid = 0; const pend = new Map();
ws.onmessage = e => { const m = JSON.parse(e.data); if (pend.has(m.id)) { pend.get(m.id)(m); pend.delete(m.id); } };
const send = (method, params = {}) => new Promise(r => { const i = ++mid; pend.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const ev = async x => { const m = await send('Runtime.evaluate', { expression: x, awaitPromise: true, returnByValue: true }); if (m.result?.exceptionDetails) throw new Error(JSON.stringify(m.result.exceptionDetails).slice(0, 500)); return m.result.result.value; };
const done = code => { try { ws.close(); } catch {} chrome.kill(); server.close(); process.exit(code); };

try {
  const sc = mode === 'stills' ? 1 : SCALE;
  await send('Page.navigate', { url: `${HTTP}/${rel}?t=0&scale=${sc}${QUERY ? '&' + QUERY : ''}` });
  for (let i = 0; i < 80; i++) { await wait(400); if (await ev('typeof window.renderAt === "function" && typeof window.ready !== "undefined"')) break; }
  await ev('Promise.resolve(window.ready).then(() => true)');
  if (mode === 'events') { const evs = await ev('JSON.stringify(window.EVENTS || [])'); writeFileSync(out, evs); console.log(`${JSON.parse(evs).length} events -> ${out}`); done(0); }
  if (mode === 'stills') {
    mkdirSync(out, { recursive: true });
    for (const t of rest.map(Number)) { const b = await ev(`(async()=>{ await renderAt(${t}); return document.getElementById('c').toDataURL('image/jpeg', 0.88).split(',')[1]; })()`); writeFileSync(join(out, `${t.toFixed(2)}.jpg`), Buffer.from(b, 'base64')); }
    console.log(`stills -> ${out}`); done(0);
  }
  const total = await ev('window.TOTAL'), n = Math.round(total * FPS), t0 = Date.now();
  const venc = ALPHA ? ['-c:v', 'prores_ks', '-profile:v', '4444', '-pix_fmt', 'yuva444p10le', '-vendor', 'apl0'] : ['-c:v', 'libx264', '-preset', 'medium', '-crf', '16', '-pix_fmt', 'yuv420p', '-movflags', '+faststart'];
  const aud = AUDIO ? ['-i', AUDIO, '-map', '0:v', '-map', '1:a', ...(ALPHA ? ['-c:a', 'pcm_s16le'] : ['-c:a', 'aac', '-b:a', '320k'])] : [];
  mkdirSync(dirname(resolve(out)), { recursive: true });
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', ALPHA ? 'png' : 'mjpeg', '-i', '-', ...aud, ...venc, '-t', String(n / FPS), resolve(out)], { stdio: ['pipe', 'ignore', 'pipe'] });
  let err = ''; ff.stderr.on('data', d => err += d); const fin = new Promise((ok, no) => ff.on('close', c => c === 0 ? ok() : no(new Error(err || 'ffmpeg failed'))));
  const type = ALPHA ? "'image/png'" : "'image/jpeg', 0.95";
  for (let f = 0; f < n; f++) {
    const len = await ev(`(async () => { await renderAt(${f / FPS}); window.__f = document.getElementById('c').toDataURL(${type}).split(',')[1]; return window.__f.length; })()`);
    let b64 = ''; for (let o = 0; o < len; o += 4e6) b64 += await ev(`window.__f.slice(${o}, ${o + 4e6})`);
    if (!ff.stdin.write(Buffer.from(b64, 'base64'))) await new Promise(r => ff.stdin.once('drain', r));
    if (f % (FPS * 2) === 0) process.stdout.write(`\r${f}/${n} frames`);
  }
  ff.stdin.end(); await fin; console.log(`\nSAVED ${out} (${n} frames at ${FPS} fps, ${((Date.now() - t0) / 60000).toFixed(1)} min)`); done(0);
} catch (e) { console.error('FAILED:', e.message); done(1); }
````

### `mix.py`
Places SFX on named beats, checks sync, writes the SFX track.

````python
# Sound design mixer: places sound effects from a local library on the animation's beats and writes one WAV, then checks
# that every hit really lands on its beat.
#   python3 mix.py cues.json "<out SFX.wav>" --lib "<library folder>" [--lib "<another>"] [--events events.json] [--len 20.2]
#                  [--gain dB] [--quant 12]
# events.json: the page's window.EVENTS ([{name, t}], from `node render.mjs events page.html events.json`), so cues are placed
#   by name ("event": "card.open") and stay in sync when the animation is re-timed.  --quant 12: snap events up to the
#   12-poses-a-second grid of a posterised animation (the frame where the change is first visible).
# A cue:  {"event": "card.open" | "at": 3.15, "offset": 0.0, "file": "part of a file name", "db": -14,
#          "align": "peak|start|end", "pitch": 1.0, "lp": 6000, "hp": 200, "dur": 2.0, "pan": 0, "pick": 0}
# A bed:  {"type": "bed", "file": ..., "event"/"at": start, "to_event"/"to": end, "db": -26, "from": 0 (seconds into the file),
#          "fade_in": 1.0, "fade_out": 1.5, "lp", "hp", "env": [["event or seconds", dB relative], ...]}   (loops if short)
import json, sys, os, subprocess, argparse, numpy as np
from scipy.signal import butter, sosfilt
SR = 48000
FILES = []
def find(name, pick=0):
    hits = [f for f in FILES if name.lower() in os.path.basename(f).lower()]
    if not hits: sys.exit(f'no sound matches "{name}"')
    return hits[min(pick, len(hits) - 1)]
def load(path):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-ac', '2', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2).astype(np.float64)
def filt(x, f, kind): return sosfilt(butter(2, f / (SR / 2), kind, output='sos'), x, axis=0)
def repitch(x, k):
    if abs(k - 1) < 1e-3: return x
    n = int(len(x) / k); idx = np.arange(n) * k; i0 = np.floor(idx).astype(int); fr = (idx - i0)[:, None]; i1 = np.minimum(i0 + 1, len(x) - 1)
    return x[i0] * (1 - fr) + x[i1] * fr
def env(x): e = np.abs(x).max(1); w = int(0.01 * SR); return np.convolve(e, np.ones(w) / w, 'same')
def onset(x): e = env(x); return int(np.argmax(e > e.max() * 0.08))
def tail_end(x): e = env(x); idx = np.where(e > e.max() * 0.05)[0]; return int(idx[-1]) if len(idx) else len(x)
def main():
    ap = argparse.ArgumentParser(); ap.add_argument('cues'); ap.add_argument('out'); ap.add_argument('--lib', action='append', required=True)
    ap.add_argument('--events'); ap.add_argument('--len', type=float, default=None); ap.add_argument('--gain', type=float, default=0); ap.add_argument('--quant', type=float, default=0)
    a = ap.parse_args()
    for lib in a.lib: FILES.extend(sorted(os.path.join(d, f) for d, _, fs in os.walk(lib) for f in fs if f.lower().endswith(('.wav', '.aif', '.aiff', '.mp3', '.flac')) and not f.startswith('._')))
    EV = {e['name']: e['t'] for e in json.load(open(a.events))} if a.events else {}
    q = (lambda t: np.ceil(t * a.quant - 1e-6) / a.quant) if a.quant else (lambda t: t)
    def when(c, key='event', fallback='at'):
        if key in c:
            if c[key] not in EV: sys.exit(f'unknown event "{c[key]}"')
            return q(EV[c[key]]) + c.get('offset', 0)
        return c[fallback] + c.get('offset', 0)
    def tval(v): return q(EV[v]) if isinstance(v, str) else v
    L = a.len or EV.get('end') or 20; N = int(L * SR); mix = np.zeros((N + SR * 4, 2)); cache = {}; placed = []
    for c in json.load(open(a.cues)):
        f = find(c['file'], c.get('pick', 0))
        if f not in cache: s0 = load(f); cache[f] = s0 / (np.abs(s0).max() + 1e-9)
        s = repitch(cache[f], c.get('pitch', 1.0))
        if c.get('lp'): s = filt(s, c['lp'], 'low')
        if c.get('hp'): s = filt(s, c['hp'], 'high')
        if c.get('type') == 'bed':   # a long ambient layer: looped to length, faded, automated
            t0 = when(c); t1 = tval(c['to_event']) if 'to_event' in c else c.get('to', L); n = int((t1 - t0) * SR); off = int(c.get('from', 0) * SR)
            src = s[off:] if off < len(s) else s; reps = int(np.ceil(n / max(1, len(src)))) + 1; body = np.concatenate([src] * reps)[:n].copy()
            g = np.full(n, 10 ** (c['db'] / 20)); tt = np.arange(n) / SR + t0
            if c.get('env'): pts = sorted((tval(p[0]), p[1]) for p in c['env']); g *= 10 ** (np.interp(tt, [p[0] for p in pts], [p[1] for p in pts]) / 20)
            fi, fo = int(c.get('fade_in', 0.5) * SR), int(c.get('fade_out', 1.0) * SR)
            if fi: g[:fi] *= np.linspace(0, 1, fi) ** 2
            if fo: g[-fo:] *= np.linspace(1, 0, fo) ** 2
            st = int(t0 * SR); mix[st:st + n] += body * g[:, None]; print(f"BED {t0:6.2f}-{t1:5.2f}  {c['db']:+5.1f} dB  {os.path.basename(f)[:64]}"); continue
        if c.get('dur'): n = int(c['dur'] * SR); s = s[:n].copy(); fade = min(n, int(0.08 * SR)); s[-fade:] *= np.linspace(1, 0, fade)[:, None]
        pan = c.get('pan', 0); s = s * 10 ** (c['db'] / 20) * np.array([np.sqrt((1 - pan) / 2), np.sqrt((1 + pan) / 2)]) * 1.41
        al = c.get('align', 'peak'); ref = {'peak': int(np.argmax(env(s))), 'start': onset(s), 'end': tail_end(s)}[al]
        t = when(c); st = int(t * SR) - ref
        if st < 0: s = s[-st:]; ref += st; st = 0   # starts before 0: trim the head, the aligned point stays on the beat
        nn = min(len(s), len(mix) - st); mix[st:st + nn] += s[:nn]; placed.append((t, al, c.get('event', ''), os.path.basename(f), (st + ref) / SR))
    mix = mix[:N] * 10 ** (a.gain / 20); fo = int(0.6 * SR); mix[-fo:] *= np.linspace(1, 0, fo)[:, None]
    pk = np.abs(mix).max(); mix *= (10 ** (-1.0 / 20) / pk) if pk > 10 ** (-1.0 / 20) else 1
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'pcm_s24le', a.out], input=mix.astype(np.float32).tobytes(), check=True)
    # sync check: where does each cue's aligned point actually sit (its own placement), and how far from the beat?
    worst = 0
    for t, al, ev, name, actual in sorted(placed):
        err = (actual - t) * 1000; worst = max(worst, abs(err)); print(f"{t:6.3f}s  {ev[:14]:14s} {al:5s}  {err:+6.1f} ms  {name[:58]}")
    print(f"sync: {len(placed)} cues, worst offset {worst:.1f} ms (1 frame at 24 fps = 41.7 ms)   peak {20 * np.log10(np.abs(mix).max() + 1e-9):.1f} dBFS")
main()
````

### `matte_post.py`
Smooths cut-out mattes over time and tracks the head box.

````python
# Smooth Vision mattes over time (removes edge flicker), save them as alpha PNGs for the canvas,
# and track the head box for the viewfinder brackets.
# usage: python3 matte_post.py <raw_dir> <out_dir> <boxes.json>
import sys, os, json
import numpy as np
from PIL import Image

raw, out, boxjson = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)
files = sorted(f for f in os.listdir(raw) if f.endswith('.png') and not f.startswith('._'))
load = lambda i: np.asarray(Image.open(os.path.join(raw, files[i])).convert('L'), dtype=np.float32)

boxes = []
prev, cur = None, load(0)
for i in range(len(files)):
    nxt = load(i + 1) if i + 1 < len(files) else None
    p = prev if prev is not None else cur
    n = nxt if nxt is not None else cur
    m = 0.25 * p + 0.5 * cur + 0.25 * n
    a = np.clip(m, 0, 255).astype(np.uint8)
    la = np.dstack([np.full_like(a, 255), a])
    Image.fromarray(la, 'LA').save(os.path.join(out, files[i]), optimize=False, compress_level=3)
    # head box from a quarter-size mask
    s = a[::4, ::4] > 128
    H, W = s.shape
    rows = np.where(s[: int(H * 0.6), int(W * 0.2): int(W * 0.8)].sum(axis=1) >= 6)[0]
    if len(rows):
        y0 = rows[0]
        band = s[y0 + 12: y0 + 45]
        xs = np.where(band.any(axis=0))[0]
        if len(xs):
            x0, x1 = np.percentile(xs, 3), np.percentile(xs, 97)
            boxes.append([float((x0 + x1) / 2 * 4), float(y0 * 4), float((x1 - x0) * 4)])
        else:
            boxes.append(boxes[-1] if boxes else [960.0, 150.0, 300.0])
    else:
        boxes.append(boxes[-1] if boxes else [960.0, 150.0, 300.0])
    prev, cur = cur, nxt
    if i % 100 == 0:
        print(i, flush=True)

# smooth the box track (moving average over 9 frames) and turn into [x, y, w, h]
b = np.array(boxes)
k = 9
pad = np.pad(b, ((k // 2, k // 2), (0, 0)), mode='edge')
sm = np.array([pad[i:i + k].mean(axis=0) for i in range(len(b))])
res = []
for cx, y0, w in sm:
    bw = w * 1.3
    bh = bw * 1.25
    res.append([round(cx - bw / 2, 1), round(y0 - bh * 0.1, 1), round(bw, 1), round(bh, 1)])
json.dump(res, open(boxjson, 'w'))
print('done', len(files))
````

### `personmatte_dir.swift`
Mac only: batch person cut-out with Apple Vision. Build with `swiftc -O personmatte_dir.swift -o personmatte_dir`.

````swift
// Batch person cutout with Apple's Vision framework (free, on-device).
// usage: personmatte_dir <frames_dir> <out_dir> [quality: accurate|balanced]
// writes <out_dir>/<same name>.png greyscale mattes, same size as each frame
import Foundation
import Vision
import CoreImage
import AppKit

let a = CommandLine.arguments
guard a.count >= 3 else { print("usage: personmatte_dir in_dir out_dir [accurate|balanced]"); exit(1) }
let inDir = URL(fileURLWithPath: a[1]), outDir = URL(fileURLWithPath: a[2])
let q: VNGeneratePersonSegmentationRequest.QualityLevel = (a.count > 3 && a[3] == "balanced") ? .balanced : .accurate
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let files = (try! FileManager.default.contentsOfDirectory(atPath: inDir.path)).filter { $0.hasSuffix(".jpg") && !$0.hasPrefix("._") }.sorted()
let ctx = CIContext()
let seq = VNSequenceRequestHandler()
let t0 = Date()
for (i, f) in files.enumerated() {
  let out = outDir.appendingPathComponent((f as NSString).deletingPathExtension + ".png")
  if FileManager.default.fileExists(atPath: out.path) { continue }
  autoreleasepool {
    guard let ci = CIImage(contentsOf: inDir.appendingPathComponent(f)) else { return }
    let req = VNGeneratePersonSegmentationRequest()
    req.qualityLevel = q
    req.outputPixelFormat = kCVPixelFormatType_OneComponent8
    do { try seq.perform([req], on: ci) } catch { print("fail \(f)"); return }
    guard let buf = req.results?.first?.pixelBuffer else { return }
    var m = CIImage(cvPixelBuffer: buf)
    m = m.transformed(by: CGAffineTransform(scaleX: ci.extent.width / m.extent.width, y: ci.extent.height / m.extent.height))
    guard let cg = ctx.createCGImage(m, from: ci.extent) else { return }
    try? NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!.write(to: out)
  }
  if i % 100 == 0 { print("\(i)/\(files.count) \(String(format: "%.1f", Date().timeIntervalSince(t0)))s"); fflush(stdout) }
}
print("done \(files.count) in \(String(format: "%.1f", Date().timeIntervalSince(t0)))s")
````

### `cues_example.json`
Example sound cues for the starter page. `file` is part of a file name in your `sfx/` folder, so rename your sounds to include these words or edit the names.

````json
[
 {
  "file": "whoosh",
  "db": -26,
  "align": "peak",
  "at": 3.0
 },
 {
  "file": "pop",
  "db": -24,
  "align": "peak",
  "event": "pul"
 },
 {
  "file": "select",
  "db": -30,
  "align": "peak",
  "event": "sel"
 },
 {
  "file": "mouse-click",
  "db": -24,
  "align": "peak",
  "event": "click"
 },
 {
  "file": "stretch",
  "db": -30,
  "align": "start",
  "at": 2.15
 },
 {
  "file": "type",
  "db": -31,
  "align": "start",
  "event": "prompt",
  "dur": 0.5
 },
 {
  "file": "enter",
  "db": -25,
  "align": "peak",
  "event": "send"
 },
 {
  "file": "digital click",
  "db": -26,
  "align": "peak",
  "at": 4.3
 },
 {
  "file": "digital click",
  "db": -27,
  "align": "peak",
  "at": 4.6,
  "pitch": 1.06
 },
 {
  "file": "digital click",
  "db": -27,
  "align": "peak",
  "at": 4.9,
  "pitch": 1.12
 },
 {
  "file": "whoosh",
  "db": -27,
  "align": "peak",
  "at": 6.75
 },
 {
  "file": "high click",
  "db": -31,
  "align": "peak",
  "at": 7.2
 },
 {
  "file": "high click",
  "db": -31,
  "align": "peak",
  "at": 7.8,
  "pitch": 1.08
 },
 {
  "file": "riser",
  "db": -31,
  "align": "end",
  "event": "bosh"
 },
 {
  "file": "pop",
  "db": -23,
  "align": "peak",
  "event": "bosh",
  "pick": 1
 },
 {
  "file": "whoosh",
  "db": -26,
  "align": "peak",
  "at": 12.8
 },
 {
  "file": "pop",
  "db": -28,
  "align": "peak",
  "at": 13.4
 },
 {
  "file": "digital click",
  "db": -27,
  "align": "peak",
  "event": "tag"
 }
]
````

