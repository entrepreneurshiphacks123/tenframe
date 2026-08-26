# Style 8: POV Documentary (time-travel vlog)

First-person selfie-vlog into a real place, era, or world. One host explores, bumps into things,
talks to locals, and teaches something genuinely surprising. Documentary tone, no music, ambient
sound only. 16:9. Default runtime about 3 minutes as 7 continuous scenes of roughly 28 seconds.

**Read `scriptcraft.md` first, and do not skip it.** In this format the script IS the product.
Everything else is table stakes.

---

## The non-negotiable look

- **Selfie-vlog POV.** Wide-angle front camera, mild barrel distortion, arm extended, handheld sway.
- **16:9**, ambient diegetic audio only. No music bed. Ever.
- **Documentary realism.** Natural light, film grain, real skin texture, living-moment staging.
- **Facts land as things the host is realizing**, not stating. One awe beat, one micro-joke, one
  warm human exchange per episode, minimum.
- **Close on dramatic irony.** The host knows the future; the people on screen do not.

## Host fork: decide this BEFORE anything else

Seedance blocks photorealistic human faces in reference images. That gate is upstream at ByteDance
and fires on every provider. See `character-sheet.md`. So the host choice picks your renderer.

| Host | Identity method | Renderer | Cost |
|---|---|---|---|
| **Synthetic (default)** | Character described in TEXT, identical block pasted into every scene prompt, `seed` pinned. Only humanless refs passed (location plates, props). | Seedance 2.5, `render_seedance.sh` | Baseline |
| **A real person** (you, a founder, a hired host) | Photoreal character sheet per `character-sheet.md` | **Not Seedance.** Runway Gen-4 References, Kling, Veo, or self-hosted Wan | Higher, and outside `render_seedance.sh` |

Do not launder a real face through Seedream to dodge the gate. That is a ToS problem, not a
workaround. If the host must be a real person, say so up front and route the render, because it
changes the script (Runway and Kling hold shorter takes, so the beat length drops).

**Synthetic identity block.** Write one paragraph describing the host: build, face, hair, skin,
clothing, accessories, age. Paste it **verbatim into every scene prompt**, not just the first, and
pin the same `seed` on every render. A 2.5 single pass holds one character self-consistent for a
whole 28-second take. Consistency between takes comes from the identical text plus the seed.

## Voice

Three routes, pick one and stay on it:

1. **Seedance native (default).** Put spoken lines in double quotes inside the prompt. Quotes are
   the lip-sync trigger, and 2.5 generates audio and video jointly, so mouth and sound match.
   Keep `generate_audio` on.
2. **Timbre-locked native.** As above, plus a clean 20 to 24 second voice clip passed as an audio
   reference, scoped narrowly: `[Audio1] controls only the host's voice timbre. Do not reproduce
   its sentences.` Audio refs are capped at 30.2s total.
3. **Post VO.** Render with `generate_audio` off for speech, then `gen_vo.sh` and `assemble.sh`.
   Loses lip-sync. Use only when the host is off-camera in most shots.

### Voice sample script (hand this to the person recording)

A flat monotone clones badly, so the sample has to carry the emotional range the episode uses.
Record about 90 seconds in one relaxed take, quiet furnished room, consistent phone distance, WAV
or high-bitrate MP3, do not shout. Then trim to 24 seconds using the most expressive stretch.

Read this, letting the tone actually shift on the cues:

> *(normal, easy)* "Okay, so, I still can't totally believe where I am right now. Let me just walk you through it."
>
> *(bright, excited)* "Wait. Look at that. Okay that's actually insane, it's massive, and the whole thing is painted, like real color, blues and golds everywhere. I did not expect that."
>
> *(curious, thinking out loud)* "So how does this even work? There's no money here, none. People are trading grain, bread, jars of beer. And I'm just standing in the middle of it."
>
> *(light, a small laugh)* "And yeah, everyone's staring at me. Fair. I'm the only person here in jeans and sneakers. Give me two minutes, I'll fix that."
>
> *(warm, friendly)* "A guy just handed me a piece of bread and said something really kind. I don't know half these words yet, but honestly? I think I'm getting the hang of it."
>
> *(quiet, slow, reflective)* "And this is the part that gets me. Nobody here knows how the story ends. They're just living. And three thousand years from now we'll know all their names, and they have no idea."

That covers normal, awe, curiosity, a laugh, warmth, and the quiet dramatic-irony register the
closers live in. Swap the era-specific details per episode, keep the emotional cues.

---

## Pipeline

**Step 1: Research and story.** The make-or-break step. Research the subject for what genuinely
surprises and what corrects the myth (temples painted and gilded, not bare stone; no coins, paid in
bread and beer). Mine it for the five story ingredients in `scriptcraft.md` § Finding the story.
Cross-check every shareable fact against 2 independent sources. Then write the scene-by-scene
script on the 6 laws. Read it aloud. **Do not generate until it rips and the user signs off.**

**Step 2: Host identity.** Per the fork above. Synthetic: write the identity paragraph and pick a
seed. Real person: build the sheet per `character-sheet.md` and switch renderer now.

**Step 3: Location plates.** One `gen_sheet_seedream.sh` image per environment, 16:9,
**humanless**. Myth-corrected, period-accurate, no modern elements. Humanless plates clear the
likeness gate and double as the b-roll source.

**STOP. Show the plates and the board to the user and get an explicit yes before any render (SKILL.md Rule 1, Gate B). Script approval is not board approval.**

**Step 4: Fire all scenes in parallel.** One message, many `render_seedance.sh` calls. Wall-clock
is roughly one clip's render, not the sum. Per scene:

```
render_seedance.sh scene_N.txt scene_N.mp4 28 16:9 plate_N.png [voice.mp3]
```

Prompt shape: **timed shot list** from `seedance-conversion.md`, with the host identity block
repeated in full, dialogue in double quotes, and every time range ending in "On screen at the end
of this stage: ...".

**Iterate at 480p** (`TENFRAME_RES=480p`) until face, framing, dialogue, and period accuracy all
work, then re-fire the locked prompts at 720p.

**Step 5: Review, then fix one scene at a time.** Build a filmstrip per clip and actually look at
it. Open the mp4 and listen to the audio. Then re-roll only the broken scene with a corrected
prompt, or timestamp-edit the broken seconds. Never re-roll the episode.

```
ffmpeg -i scene_N.mp4 -vf "fps=1,scale=320:-1,tile=4x3" -frames:v 1 strip_N.jpg
```

**Step 6: B-roll (optional, 0 to 2 cutaways).** They must **teach**, never fill. A bustling market
is the economy. A painted temple hall is "it was all colour and gold." Generate as
**image-to-video from your own location plate** with "smooth stabilized drone or crane, no shake."
Doing it from your own plate also dodges the output copyright classifier that rejects pure
famous-monument footage.

**Step 7: Assemble.** `assemble.sh final.mp4 "" scene_1.mp4 scene_2.mp4 ...` then append fact
cards. For the cards, check your ffmpeg build first:

```
ffmpeg -hide_banner -filters | grep drawtext
```

If `drawtext` is present, render the cards with it. If it is absent (some builds ship without it),
fall back to PIL: dark scrim over a location plate, centered serif text, saved as PNG, then
`ffmpeg -loop 1 -i card.png ... -t 3.6` per card. Do not assume either way.

Normalize every piece to one spec before concat, or the copy-concat produces garbage:
`scale=1920:1080,setsar=1,fps=30,format=yuv420p`, `-c:v libx264 -c:a aac -ar 48000 -ac 2 -b:a 192k`.
Long re-encodes exceed a 2-minute foreground shell timeout, so run the assembly as a background job
with `-preset veryfast -crf 20`.

**Step 8: Deliver.** Keep the finished file alone in a clearly named folder, give the absolute
path, and offer to open it (`open` on macOS, `xdg-open` on Linux, `start` on Windows).

---

## Per-scene issue checklist and the fix

| What you see | The fix in the prompt |
|---|---|
| Anachronisms (sunglasses, tomatoes, modern objects) | "empty hands, no modern objects" |
| Heavy makeup or kohl reading feminine on a male host | "natural bare face, NO makeup, NO eyeliner, NO kohl" |
| Objects merging (fish sunk into grain) | "separate stalls; X is NOT mixed into Y" |
| Empty throne, missing figure | "a SMALL BOY clearly seated on the throne, NOT empty" |
| Crowd morphing or facing the wrong way | "crowd stays kneeling, no one appears or disappears; all bow FACING INWARD toward the king". Facing direction is only partly controllable, so flag it honestly rather than burning re-rolls |
| Eyeline drifting off the subject | "keeps his eyes ON the [subject], following it with his gaze" |
| Strange or distorted background audio | Re-roll with "clean natural ambient only, no strange or distorted sounds" |
| Vista looks like a CG game render | Use a grounded eye-level plate (rooftop parapet plus foreground props) and "photoreal, real lens, NOT a CG render, NOT a sweeping aerial vista" |
| `partner_validation_failed` on submit | A photoreal face reached `image_urls`. Remove it, describe the host in text instead. See the host fork |
| `partner_validation_failed` on the finished video | Output copyright classifier. Usually a famous monument or a genre pastiche. Reword to a generic subject, or render from your own plate |

## Cost, in fal dollars

Per-second rates from `seedance-conversion.md`. A 28-second scene:

| Resolution | Per scene | 7 scenes | Use for |
|---|---|---|---|
| 480p | ~$6.20 | ~$43 | **Iterate here.** Validate every setup |
| 720p | ~$13.20 | ~$92 | Final render |

Re-rolls are the rule, not the exception. The checklist above lists ten failure modes. **Budget
1.3 to 1.5x**, so a finished 720p episode realistically lands at **$120 to $140**, before plates
and b-roll.

So: do all iteration at 480p, put the 720p number in front of the user before firing, and never
silently default to the expensive tier. If the host is a real person, price the alternate renderer
separately, because these numbers do not apply.

## Common mistakes

- Generating before the script is signed off. In this format that is the cardinal failure.
- Passing a photoreal face as a reference and burning a submit on the gate.
- Repeating the host description in scene 1 only. It goes in **every** prompt, in full.
- Forgetting to pin `seed`, then wondering why scene 4's host is a different person.
- Adding a music bed. This format is ambient-diegetic only.
- Letting b-roll be filler. Two teaching cutaways beat six pretty ones.
- Re-rolling a whole scene to fix three seconds. Timestamp-edit instead.
- Calling it done off a thumbnail. Build the filmstrip and listen to the audio.
