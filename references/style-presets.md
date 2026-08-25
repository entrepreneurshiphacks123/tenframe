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

## Custom
Outside these 8: get a 1–2 sentence description, rewrite it into a block in this format, confirm before building. Never use copyrighted studio/franchise names.
