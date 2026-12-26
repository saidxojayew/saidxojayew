---
name: stickman-video-pipeline
description: "Turn a category, theme, topic, or full scenario into a complete stickman video production pack: setup gate (ratio, length, light/dark theme), optional topic ideation, scene breakdown sized to length (each scene one 6–10s AI clip), JSON first-frame image prompt per scene, Gemini Omni motion prompt per scene, and a post-production layer (Uzbek captions, SFX cues, music, stitching guide). Use whenever the user gives a stickman video idea, theme, story, or script and wants ideas, scenes, storyboard, image prompts, video prompts, captions, or SFX. Trigger on 'stickman video', 'stick figure video', 'stickman short', 'whiteboard animation', 'chalkboard animation', 'stickman video ideas', 'stickman uchun scenariy', 'stickman uchun g'oya', or a pasted script mentioning stickman. Also use when stickman clips look static, stiff, or 'just a drawing'. Do NOT use for live-action or agro videos (agro-* pipeline) or a single one-off Omni prompt (gemini-omni-prompt)."
---

# stickman-video-pipeline

One skill, three stages, one output. The user hands over a theme or a finished scenario; this skill returns a production pack they can take straight into an image generator and then into Gemini Omni.

```
INPUT (category / theme / topic / full scenario)
  └─ STAGE 0  Setup gate            → ratio, length, theme (+ topic ideas if none given)
      └─ STAGE 1  Scene breakdown   → N scenes sized to length, each one 6–10s clip  ⏸ approve
          └─ STAGE 2  Image prompts → JSON, first frame of each scene
              └─ STAGE 3  Video prompts → Gemini Omni, one per scene (I2V from that frame)
                  └─ STAGE 4  Post layer → captions, SFX cues, music, stitching guide
```

The whole reason for this shape: video models only generate 6–10 seconds at a time. So the video is not written as a video — it is written as N independent clips that happen to cut together. Every stage below exists to keep those N clips looking like one film.

**And the thing that kills stickman videos is not inconsistency — it's deadness.** A pack of beautifully consistent frames where nothing has weight, nothing anticipates, and the camera never moves is just a slideshow of drawings with a voiceover. Consistency is the floor. Motion is the product. Stage 2 and Stage 3 are both written to fight staticness, and the Stage 3 ban list is not optional.

---

## Locked project defaults

These apply to every run unless the user explicitly overrides them.

| Setting | Value |
|---|---|
| Visual style | **Light theme (default):** classic whiteboard stickman — black marker line figures on white paper. **Dark theme:** chalkboard stickman — white chalk line figures on dark slate. Same rules, inverted polarity. |
| Narration language | **Uzbek** (spoken lines and post-production captions) |
| Prompt language | **English** (both JSON image prompts and Omni video prompts) |
| Video model | **Gemini Omni** (image-to-video from the generated first frame) |
| Clip length | 6–10 seconds per scene |
| Scene count | Set by target length — see the sizing table in Stage 1 |
| Text in generated media | **None.** No words, letters, or numbers inside any image or video prompt. Captions live in Stage 4 and are added in the editor. |

---

## STAGE 0 — Setup gate

Three things change every prompt downstream, so settle them before writing a single scene:

1. **Aspect ratio** — 9:16 (Shorts/Reels/TikTok), 16:9 (long-form YouTube), or 1:1. Infer it from the platform if the user named one; otherwise ask.
2. **Target length** — 30s / 45s / 60s / 90s / 2 min / 3 min / custom. Infer from platform if obvious (a "Short" is ≤60s); otherwise ask.
3. **Theme** — light (default) or dark. Only ask if the user hints at a dark/chalkboard look; otherwise default to light silently.

Ask for **all** missing items in **one** short message, then stop and wait. Never ask them one at a time, and never re-ask something the user already gave. Urgency or "just pick normal settings" doesn't skip the ratio or length questions — but it does mean: pick, state the pick in the header, and move on.

### If the user gave only a category or mood, not a topic

Don't write a video about "productivity". Offer **10 numbered topic ideas** that fit the category, mood, ratio and length, then wait for a pick (or a custom topic). Each idea is a curiosity-driven title, not a subject label — *"Why your brain loves procrastination"*, not *"Procrastination"*. Every idea must be:

- beginner-friendly and answerable in the target length
- built on a question the viewer already half-asks themselves
- physically animatable with one stickman and a few props (no abstract lectures)

Add **11. Custom topic** at the bottom. One message, then stop.

### Approval checkpoint

Run Stage 0 and Stage 1, then **stop and ask for approval** before Stages 2–4. Stage 1 is cheap to revise; the other stages are 2–3× the length of Stage 1 combined, and regenerating them because scene 4 was wrong is a waste of everyone's time. Offer three doors: approve → generate the rest; revise a named scene; change a global setting (ratio, theme, length, accent, voice). A global change means Stage 1 is recomposed and approved again — approval of an old draft is not approval of the current one.

Exception: if the user says **"full pack"**, **"hammasini bir yo'la"**, or pastes a finished scenario and asks for prompts, run everything in one pass.

---

## THE STYLE LOCK

Image generators have no memory between images. Video models have no memory between clips. If the style paragraph isn't repeated verbatim in every single prompt, scene 7 will have a different line weight than scene 2 and the video will look broken.

**Copy the block for the chosen theme, unchanged, into every image prompt (`style.style_lock`) and paraphrase its last clause into every video prompt:**

**LIGHT (default):**

> Classic whiteboard stickman animation. Completely flat, uniform, digitally clean white paper background with faint paper grain and no gradient, no vignette, no drop shadow, no lighting falloff, no three-dimensional surface. All figures and objects are drawn in solid black hand-drawn marker line, uniform medium-thick stroke weight throughout, with slightly imperfect wobbling hand-drawn edges and visible marker tip texture — never vector-smooth, never anti-aliased into grey. Stick figures: a plain circle head, a single line torso that may bow, curve, stretch or compress under force, two line arms, two line legs, simple rounded joints, no neck, no hands, no feet. Faces are minimal: two small solid black dot eyes and one single curved line mouth — nothing else, no nose, no ears, no hair unless a character requires one identifying mark. Motion is drawn, not rendered: speed lines, motion arcs, impact bursts, small dust puffs, and trailing action wobble are all drawn in the same black marker as the figures. Objects, props, and environments are drawn in the same black marker line as simple flat outlines with no shading, no perspective rendering, and no fill — except for the single accent colour, {{ACCENT}}, which is used sparingly as a flat marker fill or highlight on the one element that matters most in the frame. No visible words, letters or numbers anywhere in the image. No greys, no textures, no realistic materials, no 3D, no gradients.

**DARK:**

> Classic chalkboard stickman animation. Completely flat, uniform, deep charcoal-black slate background with faint chalk-dust haze and no gradient, no vignette, no lighting falloff, no three-dimensional surface. All figures and objects are drawn in solid white hand-drawn chalk line, uniform medium-thick stroke weight throughout, with slightly imperfect wobbling hand-drawn edges and visible chalk grain — never vector-smooth, never anti-aliased into grey. Stick figures: a plain circle head, a single line torso that may bow, curve, stretch or compress under force, two line arms, two line legs, simple rounded joints, no neck, no hands, no feet. Faces are minimal: two small solid white dot eyes and one single curved line mouth — nothing else, no nose, no ears, no hair unless a character requires one identifying mark. Motion is drawn, not rendered: speed lines, motion arcs, impact bursts, small dust puffs, and trailing action wobble are all drawn in the same white chalk as the figures. Objects, props, and environments are drawn in the same white chalk line as simple flat outlines with no shading, no perspective rendering, and no fill — except for the single accent colour, {{ACCENT}}, which is used sparingly as a flat chalk fill or highlight on the one element that matters most in the frame. No visible words, letters or numbers anywhere in the image. No greys, no textures, no realistic materials, no 3D, no gradients.

**`{{ACCENT}}`** — pick one accent colour at the start of the run and use the same one in every scene. Default to **warm marker red-orange** (light) or **bright chalk yellow** (dark) unless the user has a brand colour. Give it a **meaning** and keep it: the accent marks *the thing that matters* — the problem, the insight, the reward — so the eye learns what red means by scene 3. State the colour and its meaning once in the header.

**Name colours only in plain words.** Never put hex, RGB, HSL or Pantone notation inside any prompt — image models sometimes render a prominent `#E8503A` literally as text in the frame, and video models can read it as an instruction to draw a label. "Warm marker red-orange" and "clean white paper" are the whole specification.

### Framing is deliberately NOT in the style lock

The *drawing* is flat 2D. The *camera* is not locked. Twelve straight-on medium shots in a row is the single fastest way to make a stickman video feel like a slideshow, and it's the mistake this skill used to make. Framing is chosen fresh per scene from:

close on the head circle · extreme wide with the figure tiny · low angle looking up at something huge · high angle looking down · dutch tilt for chaos · figure cropped by the frame edge · a single detail filling the frame · over-the-shoulder behind the figure.

**Budget across a 12-scene video:** no more than four plain straight-on medium shots, at least two extremes (very wide or very close), at least one low angle, at least one tilted. Scale the budget with the scene count (roughly one-third plain mediums max, the rest varied). If your shot list doesn't hit that, you haven't finished Stage 1.

**By ratio:** 16:9 stages action left / centre / right and uses lateral tracking and negative space. 9:16 stacks vertically — foreground vs background depth, vertical reveals, things entering from top or bottom, and the top 15% and bottom 20% kept free of anything critical (that's where the app UI sits). 1:1 keeps the action compact and centre-weighted with short travel paths. Changing ratio mid-project means restaging every scene, not renaming the field.

### Character lock

If a recurring character appears (and in most stickman videos one does), give them **one** identifying mark and repeat it verbatim every scene. One mark only — the more you add, the faster the generator drifts.

Good marks: a flat {{ACCENT}} shirt/torso fill · a small black cap on the circle head · glasses drawn as two joined circles · a single hair tuft · a tie. Bad marks: clothing described in detail, a described facial expression as identity, anything requiring shading.

Write the lock once at the top of the output as e.g.:
> **MAIN** — standard black stickman, torso filled flat {{ACCENT}}, no other markings.
> **BOSS** — standard black stickman, small black cap, black necktie.

Then repeat that exact sentence inside `scene.subject` in every scene where they appear.

---

## STAGE 1 — Scene breakdown

### Sizing the pack to the target length

Scenes are 6–10s clips, so the count follows the length, not the other way round:

| Target length | Scenes | Notes |
|---|---|---|
| 30 s | 4–5 | hook · problem · turn · payoff/close — no room for mechanism, one idea only |
| 45 s | 6–7 | one mechanism scene |
| 60 s | 7–9 | the Short default |
| 90 s | 10–12 | the long-form minimum |
| 2 min | 13–15 | the pack ceiling for one response |
| 3 min+ | 15 per pass | deliver in parts of ≤15 scenes; the user says "next" for the next batch |

State the math in the header: *12 scenes × ~8 s ≈ 96 s*. If the user's scenario can't be told in the target length without rushing, say so and propose the length that fits — don't speed up the read.

### If the user gave only a theme
Write the script first, silently, then break it. Don't show a separate script section unless asked — the narration lines inside the scene table *are* the script.

**Don't invent facts.** No made-up studies, statistics, percentages, named experts or quotes. If the point needs a number and the user didn't give one, make the claim qualitative ("most people", "almost always") or ask. A stickman video with a fake "Harvard study" is a worse video than one with none.

Structure for a stickman video, in order:

1. **Hook** (scene 1) — a sharp, concrete opening line. Not a topic announcement. Something is already happening or already wrong.
2. **The problem** (2–4 scenes) — make the viewer recognise themselves. Stickman does the wrong thing; it visibly costs him something.
3. **The turn** (1–2 scenes) — the insight, the discovery, the idea. This is the visual peak. Give it the strongest image *and the biggest motion*.
4. **The mechanism** (3–5 scenes) — how it actually works. One idea per scene. This is where diagrams, arrows, counters, and splits live.
5. **The payoff** (1–2 scenes) — stickman's life visibly different. Show, don't summarise.
6. **The close** (final scene) — one line the viewer could repeat to a friend, plus the CTA if the user wants one.

### If the user gave a full scenario
Segment it — don't rewrite it. Preserve their wording, their order, and their voice. Cut only where the visual changes, never mid-idea. If a passage is too dense for 10 seconds of narration, split it across two scenes rather than speeding up the read.

### Sizing a scene
6–10 seconds of Uzbek narration is roughly **14–24 words**. Count. A scene over ~26 words gets split. A scene under ~10 words gets a beat of silence or gets merged, unless it's deliberately a hard punch line.

**Total runtime math:** state it. 12 scenes × 8s ≈ 96 seconds. Tell the user the estimate so they know whether they've built a Short (≤60s → aim for 7–9 scenes at the low end) or a long-form video.

### One event per scene — but the whole arc of it

Each scene contains exactly **one event**. Not one *movement*. Six to ten seconds is enough room for a wind-up, the hit, and the aftermath, and a clip that only contains the hit reads as a still image that twitched.

So every scene's beat is written in three parts:

- **Anticipation** — the coil, the pause, the pull-back, the breath before.
- **Action** — the event itself, fast and exaggerated.
- **Settle** — the overshoot, the wobble, the dust, the final held pose.

If you can't name all three in a short clause each, the scene isn't a scene yet. Stage 3 turns these three clauses directly into the motion of the clip.

### Energy curve

Assign every scene an energy level from 1 to 5 and make the curve actually move. Twelve scenes all at 2 is boring; all at 5 is exhausting and the peaks stop landing.

A reliable shape for 12 scenes: **4 · 2 · 2 · 4 · 5 · 4 · 2 · 3 · 3 · 4 · 4 · 5** — open strong, drop into the problem, spike on the cost, peak on the turn, ride the mechanism low with one spike, climb through payoff to the close.

Energy drives Stage 3 directly: a 5 gets a big camera move, hard physics and a loud impact; a 2 gets a slow drift, a small gesture and quiet sound.

### Stage 1 output format

```
## Scene N — [3–5 word label]  ·  ~Xs  ·  Energy X/5

**Narration (UZ):** the exact spoken line, in Uzbek
**Visual (EN):** what is drawn on the whiteboard — figures, props, layout, where the accent colour lands
**Beat (EN):** anticipation → action → settle, one short clause each
**Shot (EN):** shot size, camera angle, and the named camera move
**Handoff (EN):** what the last frame holds and how scene N+1 picks it up — a pose, a moving object, a direction of travel, a filled frame, a morph in progress
```

The **Handoff** line is what makes N clips read as one film. Every cut has two sides, and both get named: scene 6 ends *"figure frozen mid-leap, right of frame, arrow pointing off-right"* and scene 7 opens *"same arrow entering from left, figure landing"*. A scene with no handoff is a scene that will feel like a slide change.

Keep the narration conversational spoken Uzbek — the way someone actually talks to a friend, not written Uzbek. Short sentences. Direct address (`sen`/`siz` — match whatever register the user's own material uses; default to `siz` for a general audience).

---

## STAGE 2 — JSON image prompts (first frame of each scene)

One JSON block per scene, built from that scene's **Visual**, **Beat** and **Shot** fields. The **Narration** is audio — it must never leak into an image prompt.

### The first frame is not a neutral pose

This is the second half of the deadness fix. A first frame of a stickman standing symmetrically with arms at his sides gives Omni nothing to continue, so it generates a stickman standing symmetrically with arms at his sides.

**Generate the frame at the moment of maximum tension.** Two valid choices per scene, pick one deliberately:

- **The anticipation frame** — coiled, crouched, wound back, off-balance, about to fire. Best default; it hands Omni a loaded spring.
- **The impact frame** — mid-hit, mid-fall, mid-launch, limbs past anatomical, speed lines already drawn. Best for high-energy scenes.

Neutral standing frames are allowed only for a deliberate calm beat, and no more than twice in a twelve-scene pack.

### Pose rules

1. **Describe poses as angles, not emotions.** "Torso line bowed backward 30°, front leg bent to 45°, both arms trailing behind at 120°" survives generation; "looking determined" does not.
2. **Asymmetry always.** Two arms at the same angle reads as clipart. Offset every pair of limbs.
3. **Let the torso bend.** A perfectly straight vertical torso line is the stiffest possible drawing. Bow it, lean it, stretch it.
4. **Off-balance beats balanced.** Weight over one foot, or no feet on the ground at all.
5. **Draw the motion into the frame.** Speed lines behind a moving limb, a motion arc showing the path just travelled, a small dust puff at the push-off foot, an impact burst at a contact point — all in the same black marker.

### Composition rules

1. **`style_lock` is verbatim in every block.** Not summarised, not shortened. This is what holds 15 images together.
2. **`composition.framing` carries the shot size, the angle and the aspect ratio** — and it should differ meaningfully scene to scene per the framing budget above.
3. **One accent element per frame.** If two things are accented, the eye has nowhere to go and the frames stop feeling like a set.
4. **Protect the white space, but stop centring everything.** Say explicitly where the emptiness is, and push the subject off-centre, low, high, or half out of frame when the shot calls for it.
5. **Keep shot scale consistent within a shot size.** A "medium shot" in scene 3 and scene 11 should put the figure at the same height in frame — that's what makes deliberate callbacks land.
6. **Valid, paste-ready JSON.** No trailing commas. The user pastes with zero edits.
7. **No text in the frame. Ever.** No words, letters, numbers, labels, UI copy, or hand-lettered titles inside an image prompt. Image models misspell Uzbek almost every time, and once a misspelled word is baked into the first frame, Omni animates the misspelling. Message bubbles, phone screens, clocks, meters and notifications are drawn **icon-only** — an empty bubble, a bell, a hand on a dial. The caption for the scene goes in Stage 4 and is typed in the editor, where it's sharp, correctly spelled, and doesn't cost a regeneration.

### Stage 2 schema

```json
{
  "prompt": {
    "scene": {
      "description": "One dense standalone paragraph: what is drawn, where each element sits on the white field, what the accent colour marks, what moment of the action this frame catches, and the shot size / angle / aspect ratio. This field must work as a complete prompt on its own.",
      "subject": "The stick figure(s) present, each with their verbatim character-lock sentence, plus the main prop or drawn object.",
      "setting": "Flat white whiteboard field. Any environment is a few simple black marker outlines only — a horizon line, a doorway rectangle, a desk line. Never a rendered space.",
      "action": "The exact moment frozen here, described as limb angles and torso curvature, plus any drawn motion marks (speed lines, arcs, dust, impact bursts) already present in the frame."
    },
    "style": {
      "primary": "hand-drawn 2D whiteboard marker illustration  |  hand-drawn 2D chalkboard chalk illustration",
      "style_lock": "<the full STYLE LOCK block for the chosen theme, verbatim, with {{ACCENT}} resolved to a plain-word colour name>",
      "line_quality": "Uniform medium-thick solid <black marker | white chalk> stroke, hand-drawn wobble, visible <marker tip | chalk grain> texture, fully opaque, no anti-aliased grey edges.",
      "colour": "<Black line on clean white paper | White line on deep charcoal slate>. Exactly one accent colour: <plain-word colour name>, flat fill, used on <the one element>. No other colour anywhere. No colour codes, swatches or labels drawn in the image."
    },
    "composition": {
      "framing": "<9:16 vertical | 16:9 horizontal> — <shot size> at <camera angle>. The drawing itself stays flat 2D with no perspective rendering, but the framing is free.",
      "subject_placement": "Where the figure sits in the frame and where the eye lands first; where the empty white is; whether the figure is cropped by an edge.",
      "scale": "Figure height as a fraction of frame height — keep consistent across scenes of the same shot size.",
      "ui_elements": "None. No visible text, letters, numbers or labels. Any bubble, screen, clock, meter or notification is icon-only."
    },
    "technical": {
      "resolution": "ultra high definition",
      "rendering": "Clean flat 2D digital illustration mimicking a real marker on real whiteboard. No lighting, no shadow, no depth of field, no bokeh, no grain beyond faint paper texture."
    },
    "quality": {
      "include": ["6–10 positive keywords specific to THIS scene, including the pose energy and any drawn motion marks"],
      "avoid": ["text", "letters", "numbers", "captions", "labels", "watermark", "colour swatches", "3D render", "shading", "gradients", "drop shadows", "coloured background", "realistic proportions", "detailed faces", "vector-smooth lines", "extra limbs", "cluttered composition", "stiff symmetrical standing pose", "+ scene-specific failure modes"]
    }
  }
}
```

---

## STAGE 3 — Gemini Omni motion prompts

Gemini Omni is an omni model: it generates picture **and** sound in one pass. Each prompt here is an **image-to-video** prompt — the Stage 2 image is attached as the first frame, so the prompt does not re-describe the look. It describes **motion**, and it is the highest-leverage part of the whole pack.

### The Omni house voice

One flowing English paragraph, clauses joined by present participles (`coiling… snapping… overshooting… settling`), never a bulleted list, never choppy sentences. Written as a single continuous shot. Omni reads hard stops as a list of unrelated instructions and averages them into mush.

### Weave order

**camera move → anticipation → the action with its physics named → the world's reaction → drawing behaviour + style continuity → audio timed to the beats → ending state.**

### 1. Camera is a character, not a tripod

**Every clip gets a named camera move.** "Locked off" is permitted at most twice in twelve scenes, only for a punchline hold, and even then written as "locked off with a faint handheld drift" — because a perfectly frozen frame with one moving element is exactly what reads as a drawing rather than a film.

The move library, matched to what the shot is doing:

| Move | Use it for |
|---|---|
| **Push-in / snap zoom** | a realisation, a reveal, punching into a detail |
| **Pull-back reveal** | scale shock — the thing you thought was big turns out to be tiny, or vice versa |
| **Whip pan** | fast lateral transfer to a new part of the canvas; great for cutting between scenes |
| **Tracking lock** | the figure stays centred while the drawn world slides past behind him — the cheapest way to sell running |
| **Impact jolt** | the whole frame kicks and re-settles on a hit; sells weight better than any limb motion |
| **Canvas travel** | the camera moves across a drawing bigger than the frame, revealing new elements as it goes |
| **Boom up / down** | rising to show scale, dropping to press in on defeat |

Match the move to the energy: a 5 gets a whip pan or a hard impact jolt; a 2 gets a slow drift or a gentle push.

### 2. Anticipation → action → settle, always

Take the three clauses straight from the scene's **Beat** field and write them in order. This is the single biggest difference between a clip that feels animated and a clip that feels like a GIF.

> `…dropping into a deep coil for a beat, then firing upward so fast the line blurs, overshooting the top of the arc and wobbling back down into a held pose…`

### 3. Timing law: slow in, fast out, then hold

Amateur AI motion is even and constant, which is why it reads as floaty. Real animation eases into the wind-up, snaps through the action in almost no time, and then **holds dead still** on the final pose. Say all three explicitly. Never write "moves smoothly at a constant speed."

### 4. The six physics moves

Name at least two per clip, in words.

| Move | Phrasing that lands |
|---|---|
| **Anticipation** | `coiling backward for a beat before` |
| **Squash & stretch** | `his torso line stretching thin as he launches, then squashing flat on landing` |
| **Exaggeration** | `his arm whipping past his own body in a full loop` |
| **Follow-through** | `his legs still trailing behind as his body stops, snapping into line a beat later` |
| **Arcs** | `sweeping up through a wide arc rather than a straight line` |
| **Overshoot & settle** | `overshooting its mark and wobbling back into place over two shrinking bounces` |

### 5. The world reacts

A background that ignores the action is a background. Give the drawn world one reaction per clip: the ground line cracking, ripple lines pulsing outward from the impact point, nearby drawn elements flinching or ducking, the paper itself buckling and flattening, small marker debris scattering and fading.

### 6. The morph — the money move

Whiteboard's best trick, free, and almost always missing: one drawing unravelling and re-forming as another.

> `the scribbled formula rows unravelling into loose black line and re-forming as a slowly turning gear`

Use it for **2–4 transitions in a 12-scene video**, and always for the turn. Nothing else says "this is animation, not a slideshow" as fast.

### 7. Draw-on is a spice, not the meal

"Lines draw themselves on as if by an invisible marker" is the signature whiteboard move and also the trap. **Cap it at 3 of 12 scenes.** When everything draws itself on, you haven't made a stickman video — you've made a video of a hand drawing, which is precisely the "it's just a pencil drawing" complaint.

The other nine scenes get real character animation, camera, and morphs.

### 8. Audio timed to the beats

Not a shopping list of sounds — **one sound per beat**, in the same order as the motion:

> `a rising whoosh through the coil, a hard low thud on the impact frame, a short ringing tail as the dust settles`

Four layers to place each time:

- **Voice:** the exact Uzbek narration line, quoted verbatim inside the prompt, with a **fixed voice profile** repeated identically every scene — e.g. *"a warm, calm male Uzbek voice, mid-range, unhurried, speaking naturally as if to a friend, no announcer tone."* Same wording, all 15 clips, or the voice changes mid-video.
- **Motion SFX:** whoosh, thud, spring, pop, snap, crack — timed to the three beats.
- **World SFX:** the room, the crowd, the paper, the distant thing.
- **Score:** light, low, non-intrusive, set once; say "continuing underneath" so it doesn't restart every clip.

The marker squeak (`a soft squeaky felt-tip marker stroke on paper`) belongs only in the draw-on scenes. Putting it in all twelve is another way of telling the viewer they're watching someone draw.

**SFX vocabulary** — pick from here so the sound design is consistent across clips, and reuse the same cue names in Stage 4:

| Beat type | Cues |
|---|---|
| Wind-up | rising whoosh · slow creak · stretched spring · drawn breath |
| Hit / land | hard thud · snap · crack · slap · pop · impact boom |
| Reveal / idea | ding · sparkle · soft rise · bright chime · light bulb click |
| UI / world | notification ping · clock tick · typing · paper flip · swipe · click |
| Fail / drop | deflating wheeze · flat buzz · clatter · sad trombone (only for comedy) |
| Settle | short ringing tail · dust hiss · two soft bounces |

**Narration is audio-only, and it is quoted once.** Tell Omni not to add, omit, repeat, reorder or paraphrase the line, and not to show it as captions or subtitles — Omni will happily burn in a misspelled subtitle if you don't say so.

### 9. Banned phrasing

These phrases are the direct cause of dead clips. If a draft contains any of them, rewrite it before delivering.

- "locked off with no movement" / "the camera does not move" / "no camera movement at all"
- "holds perfectly still" / "motionless throughout" / "standing still"
- "a small idle bob" / "tiny idle movement" / "only a slight sway"
- "the element appears" / "the item shows up" — say **how** it arrives
- "moves smoothly at a constant speed" / "steadily and evenly"
- "static frame" / "the frame stays flat and straight-on" as the whole camera direction
- filler boosters: "epic", "8K", "masterpiece", "cinematic" used as decoration rather than a described effect

### 10. Other rules

1. **Don't re-describe the picture.** The attached first frame supplies it. Wasting the prompt on the look costs you motion control.
2. **One event per clip, full arc.** Two separate events in one prompt gets you a blurred average of both; one event with no arc gets you a still image.
3. **The Uzbek line is quoted verbatim** and appears inside the prompt, not only below it — Omni needs it in the prompt to speak it.
4. **The voice profile sentence is identical across all scenes.** Copy-paste it.
5. **State the ending state.** Where things sit at the last frame, so scene N+1 cuts cleanly — it must match that scene's **Handoff** line from Stage 1 word for word.
6. **Carry the continuity clause.** Somewhere in the paragraph, in these words or close to them: *"kinetic drawn motion and frequent visual events while preserving an identical stick-figure design, constant line weight, the same accent colour and strict continuity with the attached first frame."* Never write "rapid style changes" — Omni reads that as permission to change the drawing style.
7. **End with the negative tail**, one clause: *"…no visible words, letters, numbers, captions or subtitles, no extra limbs, no change in line weight, no 3D, no shading, no photorealism, narration spoken exactly once and never altered."* Short, always present, always last.

### Before / after

**Dead** — every failure mode at once:

> The camera stays locked off and flat straight-on with no movement, holding the full row of squares in frame, as black checkmarks draw themselves into the squares one after another as if by an invisible marker at a steady rhythm, while the figure holds his pose, and the line weight stays consistent throughout.

**Alive** — same scene, same content:

> The camera punches in tight on the first empty square then whip-pans right along the row, as the stick figure lunges after it with his torso line bowed hard forward and his marker arm cocked back behind his head for a beat before it snaps down and stamps a checkmark that overshoots the box and wobbles back inside it, each square he passes taking a hit that jolts the whole frame a few pixels and sends short ripple lines pulsing out through the paper, his trailing leg still catching up as the last mark lands in {{ACCENT}} and the camera slams to a dead hold on the finished row, with a warm, calm male Uzbek voice, mid-range, unhurried, speaking naturally as if to a friend, no announcer tone, saying: «<the exact Uzbek line>», over a rising whoosh on each cocked arm, five hard stamping thuds timed to the marks, a bright ding on the last one, and a light low sparse piano bed continuing underneath, ending on the full row held still and the camera locked.

The content did not change. The camera, the coil, the overshoot, the frame jolt, the paper reaction and the timed audio did.

### Stage 3 output format

```
## Scene N video prompt  ·  ~Xs  ·  Energy X/5

<one flowing English paragraph>

**Spoken line (UZ):** "<the exact narration>"
```

---

## STAGE 4 — Post-production layer

Everything the editor adds on top of the generated clips. None of this goes into a generation prompt.

### Caption per scene
One Uzbek caption of **3–8 words** per scene — the idea of the scene, not a transcript of the narration. Written to be read in two seconds while the voice says something slightly different. `Miyangiz qulaylikni xohlaydi`, not the whole sentence. Give a placement hint per ratio: lower-third for 16:9, upper-middle band for 9:16 (never in the bottom 20%).

### SFX cue sheet
The same cue names already timed inside each Omni prompt, listed per scene so the editor can layer or replace them: `S7 — rising whoosh (coil), hard thud (land), ding (accent lands)`. Omni's own SFX are sometimes muddy; this list is how the editor fixes that without re-generating.

### Music direction (once)
Style · tempo in BPM · emotion · where it lifts and where it drops, tied to the energy curve. Example: *lo-fi motivational, 90 BPM, soft piano and light percussion, drops to piano-only on scenes 6–7 (the problem), full kit returns on the turn.* Say "continuing underneath" in every Omni prompt so the bed doesn't restart per clip; the real bed is added in the editor.

### Stitching guide
All scenes in order; for every cut, the ending state of N and the opening state of N+1 (from the Handoff lines), plus any trim or short audio crossfade note. If the generated voice varies clip to clip — it often does — the fix is one continuous external Uzbek VO track recorded from the Stage 1 narration lines, laid over the clips with their generated SFX kept.

### Stage 4 format

```
## Post-production

| Scene | Caption (UZ) | SFX cues | Note |
|---|---|---|---|

**Music:** <one line>
**Stitching:** <one line per cut>
**VO fallback:** <one line>
```

---

## Full output contract

**Response 1 (after the setup gate):**

1. **Header** — video title, aspect ratio, theme, accent colour and its meaning, scene count, estimated total runtime, narrator profile (one sentence), music direction (one line), and the energy curve as a row of numbers.
2. **Character locks** — one line per recurring character.
3. **Stage 1** — all scenes in the Stage 1 format.
4. **Approval line** — one sentence: approve / revise scene N / change a global setting.

**Response 2 (after approval, or the same response if the user asked for the full pack):**

5. **Stage 2** — all JSON image prompts, `## Scene N image prompt`, in order.
6. **Stage 3** — all Omni video prompts, `## Scene N video prompt`, in order.
7. **Stage 4** — the post-production table, music, stitching guide, VO fallback.
8. **Closing note** — max 4 lines, verbatim:

> **How to run this:** Generate all first-frame images before generating any video — check them as a set and regenerate any frame whose line weight or accent placement drifts. Then attach each frame to its matching Omni prompt as the starting image. Nothing in the prompts asks for text — captions come from the Stage 4 table and are typed in your editor. Keep the voice-profile sentence identical across every clip; if voices still drift, lay one continuous VO track over the cut. If a clip comes back feeling static the fix is almost always a stronger anticipation beat, not more detail.

Keep commentary between sections to nothing. The output is long by design — it's a production pack, not a conversation.

## Handling partial requests

The pipeline runs whole by default, but follow the user when they scope it:

- *"just the scenes"* → Stage 1 only, then offer the rest in one line.
- *"image prompts for these scenes"* + a pasted breakdown → Stage 2 only, using their scenes as-is.
- *"video prompts"* + a pasted breakdown → Stage 3 only.
- *"redo scene 7"* → return only that scene's three artifacts, inheriting every locked default already established in the conversation.
- *"make it shorter/a Short"* → re-cut to 7–9 scenes; tighten narration, don't drop the hook or the payoff.
- *"it looks static / boring / like a drawing"* → this is a Stage 2 + Stage 3 problem, not a Stage 1 one. Keep the scenes and the narration, regenerate the frames at moments of tension and rewrite every video prompt against the ban list.
- *"give me ideas"* / *"g'oya ber"* → Stage 0 ideation only: 10 numbered titles + custom, then wait.
- *"captions / SFX / music only"* + an existing pack → Stage 4 only.
- *"dark version"* / *"chalkboard"* → swap the style lock to DARK, invert the accent default, keep everything else; it invalidates any prior approval because every prompt changes.

## Quality checks before delivering

- Ratio, length and theme are known and stated in the header; the scene count matches the sizing table; the runtime estimate is stated.
- If the user gave only a category, ten numbered ideas were offered and one was picked before any scene was written.
- Stage 1 was approved (or the user asked for the full pack) before Stages 2–4 were delivered.
- Every narration line is 14–24 Uzbek words and reads as spoken, not written, Uzbek. No invented statistics, studies or quotes.
- Every scene has a three-part beat (anticipation → action → settle), an energy rating, and a Handoff line; the energy curve visibly varies; every adjacent pair of Handoffs matches.
- The framing budget is met: ≤ one-third plain straight-on mediums, ≥2 extremes, ≥1 low angle, ≥1 tilt; staging fits the ratio.
- Every first frame is an anticipation or impact frame; at most two neutral standing frames in the pack.
- Every video prompt names a camera move; "locked off" appears at most twice.
- Draw-on appears in at most 3 scenes; there are 2–4 morphs; every clip names at least two physics moves and one world reaction.
- No banned phrase appears anywhere in Stage 3. Every Stage 3 prompt carries the continuity clause, quotes the narration exactly once as audio-only, and ends with the negative tail.
- The full style lock for the chosen theme appears verbatim in all image prompts; the accent colour is the same everywhere and named in plain words.
- **No hex, RGB, HSL or Pantone notation anywhere in any prompt. No text, letters or numbers requested inside any image or video prompt.**
- Character-lock sentences and the voice-profile sentence are byte-identical everywhere they appear.
- Stage 4 has one caption (3–8 Uzbek words) and one SFX line per scene, one music line, and a stitching entry per cut.
- All JSON parses. No narration text has leaked into any image prompt.

