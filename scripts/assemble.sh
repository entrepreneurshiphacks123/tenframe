#!/usr/bin/env bash
# Concat clips and lay a voiceover over ducked ambient (and an optional music bed).
# Adds NO on-screen text.
# Usage: assemble.sh <out.mp4> <vo_spec> <clip1.mp4> [clip2.mp4 ...]
# Env:
#   TENFRAME_MUSIC=bed.mp3   optional instrumental bed (see gen_music.sh). Looped/trimmed to
#                            length and SIDECHAIN-DUCKED under the VO, so it drops whenever
#                            the voice is speaking and comes back up in the gaps.
#   TENFRAME_MUSIC_VOL=0.25  bed level before ducking (default 0.25).
#   vo_spec:  "single.mp3"            -> one VO over the whole thing
#             "seg1.mp3,seg2.mp3"     -> one segment per clip (best alignment, e.g. 30s 2-part)
# Each VO segment plays at NATURAL pace and is padded with trailing silence to its clip's
# length (NOT time-stretched — stretching drawls the voice). Resolution is taken from clip 1.
# Requires ffmpeg.
set -euo pipefail
[ $# -lt 3 ] && { echo "usage: assemble.sh <out.mp4> <vo_spec> <clip1.mp4> [clip2 ...]"; exit 1; }
OUT="$1"; VOSPEC="$2"; shift 2
CLIPS=("$@"); WD="$(mktemp -d)"
dur(){ ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$1"; }
W="$(ffprobe -v error -select_streams v:0 -show_entries stream=width  -of default=nw=1:nk=1 "${CLIPS[0]}")"
H="$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of default=nw=1:nk=1 "${CLIPS[0]}")"

# concat clips (normalize fps/scale/sar/audio so concat is clean)
inputs=(); fc=""; n=0
for c in "${CLIPS[@]}"; do
  inputs+=(-i "$c")
  fc+="[${n}:v]fps=30,scale=${W}:${H},setsar=1[v${n}];[${n}:a]aresample=48000,aformat=channel_layouts=stereo[a${n}];"
  n=$((n+1))
done
maps=""; for ((i=0;i<n;i++)); do maps+="[v$i][a$i]"; done
ffmpeg -y -loglevel error "${inputs[@]}" -filter_complex "${fc}${maps}concat=n=${n}:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -pix_fmt yuv420p -c:a aac -b:a 192k "$WD/video.mp4"

# build VO track
if [[ "$VOSPEC" == *,* ]]; then
  IFS=',' read -ra SEGS <<< "$VOSPEC"
  voin=(); vfc=""; i=0
  for c in "${CLIPS[@]}"; do
    d="$(dur "$c")"; seg="${SEGS[$i]:-${SEGS[${#SEGS[@]}-1]}}"
    voin+=(-i "$seg")
    vfc+="[${i}:a]apad,atrim=0:${d},asetpts=PTS-STARTPTS[s${i}];"
    i=$((i+1))
  done
  vm=""; for ((j=0;j<n;j++)); do vm+="[s$j]"; done
  ffmpeg -y -loglevel error "${voin[@]}" -filter_complex "${vfc}${vm}concat=n=${n}:v=0:a=1[vo]" -map "[vo]" "$WD/vo.mp3"
else
  cp "$VOSPEC" "$WD/vo.mp3"
fi

# mix VO over ducked ambient, plus an optional sidechain-ducked music bed
MUS="${TENFRAME_MUSIC:-}"
MVOL="${TENFRAME_MUSIC_VOL:-0.25}"
if [ -n "$MUS" ]; then
  [ -f "$MUS" ] || { echo "TENFRAME_MUSIC not found: $MUS"; exit 1; }
  VD="$(dur "$WD/video.mp4")"
  ffmpeg -y -loglevel error -i "$WD/video.mp4" -i "$WD/vo.mp3" -i "$MUS" -filter_complex \
    "[1:a]volume=1.3,asplit=2[vo1][vo2];\
     [2:a]aloop=loop=-1:size=2147483647,atrim=0:${VD},asetpts=PTS-STARTPTS,volume=${MVOL}[mus];\
     [mus][vo1]sidechaincompress=threshold=0.03:ratio=6:attack=20:release=400[musd];\
     [0:a]volume=0.2[amb];\
     [amb][musd][vo2]amix=inputs=3:duration=first:normalize=0[a]" \
    -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k "$OUT"
else
  ffmpeg -y -loglevel error -i "$WD/video.mp4" -i "$WD/vo.mp3" -filter_complex \
    "[1:a]volume=1.3[vo];[0:a]volume=0.2[amb];[amb][vo]amix=inputs=2:duration=first:dropout_transition=0[a]" \
    -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k "$OUT"
fi
echo "saved $OUT ($(dur "$OUT")s, ${W}x${H})"
rm -rf "$WD"
