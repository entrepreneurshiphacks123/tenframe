# Walk-and-Talk — what it is, and how to board it

## What a walk-and-talk IS
A walk-and-talk is defined by **motion through space**. The presenter walks **continuously** through an environment, addressing the camera, while the camera moves **with** them — almost always a **backward-tracking dolly/Steadicam leading the subject** so the environment streams past = visible parallax = the felt sense of travel.

**Reference standard:** Dollar Shave Club, *"Our Blades Are F***ing Great."* The founder walks the full length of a warehouse in a near-continuous oner, deadpan to lens, passing a sequence of choreographed background gags ("stations") — a guy in a bear suit, a kid getting a haircut, a giant flag, a money cannon.

### The five non-negotiables
1. **Continuous forward locomotion.** The subject is walking the WHOLE time, never planted. If they stop, the shot is over — the stop is the payoff.
2. **Camera tracks with them.** Backward-tracking dolly/Steadicam leading the subject; environment streams past behind them (parallax). Side-track occasionally, but backward-lead is the default.
3. **Stations, not a backdrop.** Chaos/gags are a SEQUENCE the subject walks PAST — one bit of business per location along the path. NOT a single set dressed around a stationary host.
4. **Deadpan / steady delivery.** The presenter stays composed and on-message while the world escalates around them. The contrast is the authority and the comedy.
5. **The journey resolves.** Motion is the engine; it arrives somewhere (the product / the payoff / the calm). The camera only stops when the subject does, at the end.

### It is NOT
- A person standing in one spot talking to camera → that's a **talking-head**.
- VO laid over b-roll of someone walking → that's **b-roll**, not a walk-and-talk.
- Chaos happening *around* a stationary host → no travel = no walk-and-talk.

## How to BOARD it — storyboards SHOW motion
A storyboard is **not** a row of portraits. (Hollywood boards have always shown motion.) Every panel must encode movement with standard boarding vocabulary:

- **Subject motion arrow** — an arrow showing where the figure moves (usually toward camera / forward); draw the figure **mid-stride**, foot lifted, body angled forward.
- **Camera-move notation** — label each panel's move: `DOLLY BACK`, `TRACK WITH`, `PUSH IN`, `WHIP`, `CRANE`. A walk-and-talk's spine is `DOLLY BACK / TRACK WITH SUBJECT`.
- **Action / speed lines** — on flying paper, passing people, the mail cart, etc., to show direction and speed.
- **Position progression** — the subject's position in the FRAME and in the SPACE changes panel to panel (entrance → mid-room → far end). **If the figure is in the same spot in every panel, the board has failed.**
- **Background blocking arrows** — show where each station's players move (secretary lunging for a phone, mail boy crossing the path).

A correct walk-and-talk board reads as a moving sequence even as stills — the arrows, camera labels, and changing positions carry the motion. That is the entire craft of boarding. When prompting an image model for the sheet, **explicitly request these arrows and camera-move labels in each frame** and describe the subject's changing position; do not let it default to centered portraits.

## Translate the board → Seedance prompt
Carry the motion into the render prompt explicitly:
- *"Continuous backward-tracking Steadicam leading the subject; he walks forward the entire shot; the background streams past with parallax and subtle motion blur."*
- Name the **station** the subject passes in this clip.
- *"He never stops walking"* (except the final payoff clip, where the camera settles as he stops).
- Keep him **mid-stride**: foot lifted, body angled forward, environment receding behind.
