#!/bin/sh
# Writes the media VLC's screens show into a folder (the app's Documents):
# two short videos made from FFmpeg's test patterns and four sine-tone songs
# on two albums by two artists, tagged so VLC's media library can group them.
# All of it is generated, so it's ours to use; nothing is downloaded.
#
# Usage: apps/vlc-ios/make-media.sh <dir>     (needs ffmpeg)
#
# -bitexact and one thread keep the files the same from run to run, so
# durations, sizes and thumbnails don't change between captures.
set -eu
out=${1:?usage: make-media.sh <dir>}
mkdir -p "$out"
command -v ffmpeg >/dev/null || { echo "make-media.sh needs ffmpeg" >&2; exit 1; }

ff() { ffmpeg -nostdin -hide_banner -loglevel error -y -threads 1 "$@"; }
exact="-fflags +bitexact -flags:v +bitexact -flags:a +bitexact"

# video FILE TITLE SOURCE SECONDS HZ
video() {
  # shellcheck disable=SC2086 # $exact is several options
  ff -f lavfi -i "$3=size=640x360:rate=25:duration=$4" \
    -f lavfi -i "sine=frequency=$5:sample_rate=44100:duration=$4" \
    -c:v libx264 -preset veryfast -pix_fmt yuv420p -g 50 \
    -c:a aac -b:a 96k -ac 2 \
    -map_metadata -1 -metadata title="$2" \
    $exact -movflags +faststart "$out/$1"
}

# song FILE TITLE ARTIST ALBUM TRACK SECONDS HZ
song() {
  # shellcheck disable=SC2086
  ff -f lavfi -i "sine=frequency=$7:sample_rate=44100:duration=$6" \
    -c:a aac -b:a 96k -ac 2 \
    -metadata title="$2" -metadata artist="$3" -metadata album_artist="$3" \
    -metadata album="$4" -metadata track="$5" -metadata genre="Test Tones" \
    -metadata date=2026 $exact "$out/$1"
}

video "Test Pattern.mp4" "Test Pattern" testsrc2 12 440
video "Color Bars.mp4" "Color Bars" smptehdbars 30 1000

song "01 Concert A.m4a" "Concert A" "Sine Ensemble" "Pure Tones" 1 41 440
song "02 Middle C.m4a" "Middle C" "Sine Ensemble" "Pure Tones" 2 27 261.63
song "01 Low Hum.m4a" "Low Hum" "Oscillator Trio" "Night Signals" 1 33 110
song "02 High Whistle.m4a" "High Whistle" "Oscillator Trio" "Night Signals" 2 19 1760
