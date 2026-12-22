# Style Presets

Copy the relevant block into the VISUAL STYLE section of the sheet prompt. These are written to clear moderation — never name copyrighted studios/franchises in the prompt.

## 1. Premium 3D Animation
*User says: Pixar / Disney / animated film / 3D / family animation. ⚠️ Never write "Pixar"/"Disney".*
```
Stylized photorealistic 3D animated film aesthetic, premium family-film studio quality,
soft global illumination, expressive character design with large warm eyes and friendly
proportions, subtle subsurface scattering on skin, rich material detail, cinematic color
grading with warm highlights and gentle shadows, shallow depth of field on close-ups,
painterly background bokeh, polished high-budget animated movie look.
```

## 2. Claymation
*User says: claymation / clay / stop-motion / Aardman / handcrafted. ⚠️ Never write "Aardman"/"Wallace and Gromit".*
```
Handcrafted stop-motion claymation aesthetic, visible plasticine clay texture with subtle
fingerprint imperfections, sculpted character forms with rounded proportions and oversized
features, matte clay surface finish with soft specular highlights, miniature set design with
handmade props, warm studio tungsten lighting, slight texture grain, charming imperfect
handmade quality, soft shadows, stop-motion film feel with crafted physical materials.
```

## 3. Realistic UGC Ad
*User says: UGC / iPhone / phone-shot / authentic / TikTok / candid.*
```
Authentic user-generated content aesthetic, shot-on-phone realism, natural unposed framing,
soft available daylight or warm indoor lighting, slight handheld feel without being shaky,
real-person proportions and natural skin texture, casual everyday clothing and settings,
lifestyle-blogger color palette, honest and approachable tone, relatable and unfiltered.
```

## 4. POV-Style Ad
*User says: POV / first-person / immersive / hands-only.*
```
First-person point-of-view perspective throughout, immersive hands-and-arms framing with the
character's hands visible at the bottom interacting with objects, slight wide-angle lens feel,
subject's perspective looking down at workspace or out into environment, no third-person view
of the main character's face or body, natural eye-level angle, authentic phone-capture quality.
```

## 5. Origami / Paper-Craft
*User says: origami / paper / papercraft / folded paper / paper animation / cut-paper craft ad.*
```
Handcrafted origami paper-craft aesthetic, every character, prop, and set piece constructed
from folded and cut paper, visible crease lines and crisp folded edges, subtle paper-grain
texture, layered paper diorama sets with real depth between cutout layers, matte
construction-paper surfaces in a cohesive limited color palette, soft studio lighting with
gentle shadows falling between the paper layers, slight handmade imperfection at fold seams,
stop-motion paper animation feel, clean uncluttered compositions, charming tactile
crafted-by-hand quality.
```
*Notes:* the signature scene transition is paper **folding/unfolding** into the next scene — put it in the Seedance prompt; keep camera moves simple (push-ins, top-down tilts), the paper does the acting. Decide up front whether the **product** stays photoreal inside the paper world (default — pass the real product image per Rule 4, strongest for the product moment) or gets paper-ified to match; confirm with the user. Style consistency across every scene is the whole trick: name the same paper elements (character, key props) in every panel so the world doesn't drift.

## 6. Cinematic Slice-of-Life
*User says: slice of life / cinematic / day in the life / morning routine / ritual / quiet moment. This look pairs with a different pipeline: read `references/slice-of-life.md` (per-beat rendering + character identity sheet) before boarding.*
```
Ultra-realistic cinematic live-action aesthetic, natural available light from windows or
practical lamps, soft film-like color grade with gentle warmth, shallow depth of field with
soft background falloff, intimate steady framing, true-to-life skin texture and fabric
detail, lived-in domestic settings with natural believable clutter, muted authentic color
palette, quiet contemplative tone, documentary-adjacent realism with cinema-grade lighting.
```
*Notes:* non-verbal format. No dialogue, ambient sound or light instrumental only, hard cuts between beats, product incidental and never pitched.

## 7. Exaggerated 3D Explainer
*User says: 3D explainer / weird 3D / big head character / "what actually happens when" / science short / viral 3D animation / Zack-style. Vertical short-form. This look pairs with a different pipeline: read `references/explainer-3d.md` (idea filter, character bible, shot list, QC gate) before boarding.*
```
Exaggerated stylized 3D animation, surreal character proportions with oversized heads and
small bodies, big expressive eyes and pushed cartoon facial expressions, slightly uncanny
but appealing character design, hyperdetailed dreamlike environments with dense props and
depth, saturated punchy color palette, strong volumetric lighting and rim light, glossy and
soft-matte material mix, aggressive cinematic framing with extreme angles and shallow depth
of field, high-contrast render, playful weird physics, polished short-form animation look.
```
*Notes:* 9:16 vertical, 20 to 60 seconds, 8 to 12 visual beats. **The likeness gate applies to this style too** (verified 2026-08-25): a cartoon character sheet from Seedream was rejected by Seedance. The gate is unstable session to session, so probe the sheet at 4s/480p first (input bounces are free), then fall back to character-in-TEXT plus a humanless location plate. Read `references/explainer-3d.md` before rendering. Negatives to append every time: `no photorealistic humans, no uncanny valley realism, no flat 2D rendering, no stock-photo composition, maintain exaggerated proportions`. Every shot needs one camera intent and one action. Narration comes from `gen_vo.sh`, never from the model.

## 8. POV Documentary
*User says: time travel vlog / POV documentary / "I went to X" / history vlog / first-person doc / selfie vlog / immersive documentary. This look pairs with a different pipeline: read `references/pov-doc.md` (host fork, scene structure, issue checklist, cost ladder) before boarding.*
```
Handheld first-person selfie-vlog documentary aesthetic, wide-angle front-facing phone camera
with mild barrel distortion, host's arm extended holding the camera so the face fills the
near frame with the world behind, natural handheld sway and micro-shake, available natural
light, fine film grain, true skin texture and real fabric detail, period-accurate living
environment with people going about ordinary business in the background, muted documentary
color grade, no music, ambient diegetic sound only, present-tense you-are-there realism.
```
*Notes:* 16:9. Scenes of roughly 28 seconds, about 7 to a 3-minute episode, fired in parallel. **Different from Style 4 (POV-Style Ad)**: Style 4 is hands-only with no face on camera, this one is a talking host whose face is the anchor. Decide the host fork before anything else, because a real photoreal face cannot render on Seedance and moves the whole job to Runway, Kling, Veo, or Wan. Dialogue goes in double quotes inside the prompt (quotes trigger lip-sync on 2.5). Ambient audio only, never a music bed.

## 9. 2D Cel Body-World
*User says: 2D animation / cel animation / hand-drawn / cartoon / inside-the-body cartoon / that early-2000s cartoon look / not Pixar. The natural home for any "what happens inside you" explainer. Pairs with `references/explainer-3d.md` for structure (idea filter, beat count, QC) but swap this block in for the 3D one.*
```
Bold traditional 2D cel animation in the early-2000s Western theatrical feature style,
thick confident black ink outlines of even weight on every character and prop, completely
flat fully-saturated cel colour fills with hard-edged shadow shapes and zero gradients,
graphic painted backgrounds in clean blocked colour with crisp edges, heavy caricature
character design with strong jaws and rubbery squash-and-stretch acting, punchy high-chroma
palette with deep saturated shadow colour, dynamic low-angle and high-angle staging with
strong readable silhouettes, hand-inked speed lines and smear frames on fast movement,
animated on twos so motion has snap and weight, clean cel-paint finish.
```
*Notes:* Works in any aspect. **This is the style to reach for when the subject is inside a body, a machine, or anywhere a camera cannot go** (see `references/ai-tells.md` §3). **Being flat and drawn does NOT get a character sheet past the Seedance likeness gate** (tested 2026-08-25, supplement build): a bold flat-cel 2D sheet bounced with `partner_validation_failed`, exactly like the 3D one. Isolation probe the same day: the 2D sheet alone BOUNCED, a photoreal product cutout alone PASSED. Read the gate as rejecting **any drawn or rendered human character sheet**, 2D or 3D. Plan for character-in-TEXT plus humanless plates and a product cutout from the start; probe the sheet only if you want the free lottery ticket. Negatives to append every time: `no 3D rendering, no CGI, no photorealism, no volumetric lighting, no gradient shading, no glossy materials, no depth-of-field blur, no pencil sketch, no crosshatching, no watercolour wash, no paper or canvas texture, no soft pastel palette, no storybook illustration look, no anime, no manga, no large glossy anime eyes, no screentone`. **The two failure modes are soft and Eastern**: ask for flat saturated cel and thick even ink or it drifts to storybook watercolour; ban anime explicitly or the faces drift there.

**Put the style block FIRST, and scrub the rest of the prompt for words that fight it** (learned 2026-08-25 after two failed re-rolls). A style block at the BOTTOM of a long prompt gets diluted, and the generator anchors on whatever mood language is in the setting, lighting and footer lines instead. "Warm sunlit," "soft golden glow," "cosy" will produce storybook watercolour no matter how long the negatives list is, because three content lines outvote one style paragraph. Lead with `STYLE FIRST, THIS OVERRIDES EVERYTHING BELOW:`, then rewrite the setting and footer copy in the same vocabulary ("flat saturated blocks, hard shadow edges, no glow anywhere"). Also drop the photoreal product reference from the SHEET for this style: a warm product photo drags the whole board back toward realism. Pass the real cutout at RENDER time instead, where product fidelity actually matters (Rule 4), and put exact label text in a post overlay (Rule 3). The killer tell for this style is constant-velocity motion: demand acceleration into each move and a settle after it, and hold a beat after the key action.

## 10. Chalkboard Explainer
*User says: chalkboard / whiteboard / hand-drawn explainer / teach me / draw it out / doodle video.*
```
Hand-drawn chalk illustration on a dark slate board, white and pale colored chalk with
visible pressure variation, dusty broken edges where the stick lifts, faint eraser ghosts
of earlier marks, slightly wobbly imperfect linework with hand tremor at the turns, simple
diagrammatic figures and arrows built up stroke by stroke, a real hand entering frame to
draw, warm classroom light raking across the board texture.
```
*Notes:* Converts on an under-warm audience because the viewer learns before anyone asks for money. **The tell is speed**: the drawing must run at the pace of the voiceover, never faster. Vary the line, let one letter come out badly and leave it. Negatives: `no perfect vector lines, no uniform stroke width, no instant appearing text, no clean digital rendering`.

## 11. Brick-Built Toy Animation
*User says: brick animation / toy bricks / plastic blocks / that toy-block look. Never name the trademark in a prompt (Rule 8).*
```
Stop-motion animation of a world built entirely from interlocking plastic toy bricks,
glossy injection-molded plastic with visible mold seams and sprue marks, studded top
surfaces catching a hard key light, minifigure-style characters with cylindrical heads and
simple painted faces and claw hands, everything locked to a strict rectilinear brick grid
so every seam aligns, shallow tabletop depth of field, practical desk lighting.
```
*Notes:* Playful comparisons, and anything that should feel light rather than clever. **The tell is the grid**: real bricks lock to it, so every seam lines up. Generated brick worlds drift half a stud off and the studs catch light slightly too softly. Check alignment before anything else; if the seams line up, most other sins are forgiven. Negatives: `no misaligned seams, no off-grid placement, no soft rounded studs, no organic shapes`.

## 12. In-Car Confessional
*User says: in the car / car selfie / driving and talking / parked-car review / dashboard confessional.*
```
Phone camera mounted on a car dashboard looking back at the driver, natural daylight coming
through the windscreen and shifting across the face, real interior reflections on the glass,
seatbelt and headrest framing the shoulders, background outside the windows at a different
parallax speed to the interior, slight engine vibration in the frame, candid unperformed
delivery, ambient road and cabin sound.
```
*Notes:* Products people have opinions about. The car reads as private and off the cuff, so a recommendation lands like a friend rather than a brand. **The tell is static light**: generated in-car footage gives flat unchanging light and a background sliding past like wallpaper. Either commit to light moving across the face, or **park the car**. A stationary car is more believable than a moving one with frozen light. Negatives: `no flat even lighting, no static background, no wallpaper parallax, no studio look`.

## 13. Two-Hander Podcast
*User says: podcast ad / interview format / two people talking / mic setup / skeptic and expert.*
```
Two people seated across a table in a warm acoustically treated room, large broadcast
microphones on boom arms between them, two-camera setup cutting between a wide two-shot and
tighter singles, soft key light with practical lamps behind, casual clothing, natural
overlapping conversational energy, shallow depth of field, muted contemporary color grade.
```
*Notes:* For products that need explaining, because a skeptic can ask the question the customer is already asking. **The tell is politeness**: real conversation overlaps constantly, generated dialogue waits its turn every single time. Both voices also tend to sit at identical mic distance in identical room tone. Write overlap in deliberately, and vary the two mic perspectives. Negatives: `no perfectly alternating dialogue, no identical room tone on both voices, no symmetrical framing`.

## 14. Vox-Style Motion Explainer
*User says: vox style / motion graphics / explainer video / kinetic typography / editorial animation / infographic ad / "explain this like a documentary". Pairs with its own pipeline: read `references/vox-explainer.md` (brief, board, 3-variant probe, on-screen-text trap) before boarding.*
```
Flat editorial motion-graphics documentary explainer, bold vector shapes with hard edges and
no gradients, thick condensed sans-serif kinetic typography as a primary design element,
paper-cut and collage textures with visible torn edges, subtle halftone and newsprint grain,
animated graphic devices (arrows, circles, underlines, highlight strokes, stamps, brackets),
cut-out photographic elements sitting on flat colour blocks, generous negative space,
restrained 3 to 4 colour palette with one hot accent, simple data visualisation drawn in the
same flat language as everything else, hard cuts and whip-pan slides, confident editorial
layout.
```
*Notes:* Any aspect. Use when the ad needs an ARGUMENT rather than a mood: a comparison, a mechanism, a number that reframes the category, a myth correction. Rarely has human characters, so the likeness gate usually does not apply. **This style does NOT render on a video model.** It is made of typography, and no video model can spell (Seedance, Veo, Wan and Kling all warp letters). The graphics core is built in HTML/CSS/JS and captured frame-perfect with `scripts/capture_html.sh`: crisp type, your brand font, correct spelling, free to re-render. A video model is used only for an optional photoreal b-roll beat composited around it. Negatives to append every time: `no 3D, no CGI, no photorealism, no cinematic depth of field, no lens flare, no live action footage, no heavy gradients, no soft shadows, no stock-photo composition`. Board with `gen_sheet.sh` (gpt-image-2), which holds flat layouts and legible type better than Seedream.

## 15. Stickman Kinetic Explainer
*User says: stickman / stick figure / line animation / kinetic explainer / motivational short / "explain it with stick figures" / minimalist animation / doodle motion. Pairs with its own pipeline: read `references/stickman.md` (setup gate, character lock, the two canvas traps, per-clip lock repetition) before boarding.*
```
Minimalist stick-figure line animation on a completely flat uniform canvas, every character
drawn as a hollow circular head with no face, no hair and no clothing, connected to clean
single-stroke limbs and torso with no fill and no shading, uniform medium line weight
throughout with no tapering or brush variation, stable character proportions held identical
in every shot, props and diagrams built from the same plain linework, kinetic motion-graphic
transformations with objects morphing and arrows drawing themselves, up to three saturated
accent colors used only to carry meaning, generous negative space, strictly two-dimensional
presentation with no perspective depth or dimensional surface treatment in the background,
fast confident graphic motion with a visible change every two to three seconds.
```
*Notes:* Any aspect; 9:16 for paid social, 16:9 for long-form explainers. Two polarities only, and you must ask which: **light** (flat pure-white canvas, black line art) or **dark** (flat pure-black canvas, white line art). Use when the idea is a MECHANISM or a FEELING that a literal shot would make worse: overwhelm, a process, a before/after in someone's head. **No faces means the Seedance likeness gate (Rule 11) does not apply** — this is the one style that boards and renders without probing. **The tell is drift**: line weight thickens, proportions change and the figure quietly acquires a face across independently generated clips. Repeat the full character lock inside every prompt, never rely on a global block. Negatives to append every time: `no facial features, no hair, no clothing, no filled or shaded bodies, no changing line weight, no extra limbs, no photorealism, no 3D rendering, no visible words letters or numbers, no captions or subtitles, no gradients, no vignette, no drop shadows, no background texture or depth`. Board with `gen_sheet_seedream.sh`.

## 16. Code-Drawn Film
*User says: code-drawn / "animate this with code" / no AI video / case board / evidence board / paper on a desk / animated chart / "make this move". Pairs with its own pipeline: read `references/code-drawn.md` before boarding.*
```
No image or video model prompt. The scene is written in HTML, CSS and canvas, posed in 3D with
a moving camera, and captured one frame at a time with scripts/capture_html.sh.
```
*Notes:* Any aspect. Use it when the shot is made of words, cards, paper, numbers, charts, maps, timelines or your own real photos. It costs nothing to render, spells everything correctly and can be changed and re-rendered in minutes. Do not use it for people, food, water or anything that has to look filmed. Start from `templates/code-drawn/case-board.html`. **The tell is a slideshow:** flat panels sliding in at constant speed with a camera that never moves.

## Custom
Outside these 16: get a 1–2 sentence description, rewrite it into a block in this format, confirm before building. Never use copyrighted studio/franchise names.
