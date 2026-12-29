#!/bin/bash
# Rebuilds sonne-images.js from media/Sonne.
# A Sonne .jpg becomes a video when a matching .mp4 exists: first next to it in Sonne,
# then in another Sonne account, then in media/Instagram/<same account>/,
# then in any other Instagram account (shared posts).
# A Sonne .mp4 without a .jpg is listed on its own.
cd "$(dirname "$0")"
shopt -s nullglob

entries=$(
    find media/Sonne -type f -name "*.jpg"
    find media/Sonne -type f -name "*.mp4" | while read -r v; do [ -f "${v%.mp4}.jpg" ] || echo "$v"; done
)
entries=$(echo "$entries" | sort)

find_video() {
    local path="$1" account name
    case "$path" in *.mp4) echo "$path"; return ;; esac
    [ -f "${path%.jpg}.mp4" ] && { echo "${path%.jpg}.mp4"; return; }
    account=$(basename "$(dirname "$path")")
    name=$(basename "$path" .jpg)
    for c in media/Sonne/*/"$name.mp4"; do echo "$c"; return; done
    [ -f "media/Instagram/$account/$name.mp4" ] && { echo "media/Instagram/$account/$name.mp4"; return; }
    for c in media/Instagram/*/"$name.mp4"; do echo "$c"; return; done
}

{
    echo "window.archiveImages = ["
    echo "$entries" | sed 's/.*/    "&",/'
    echo "];"
    echo
    echo "// image path -> video path"
    echo "window.archiveVideoMap = {"
    echo "$entries" | while read -r p; do
        v=$(find_video "$p")
        [ -n "$v" ] && echo "    \"$p\": \"$v\","
    done
    echo "};"
} > sonne-images.js

echo "images: $(echo "$entries" | grep -c '\.jpg$')  videos: $(grep -c "\": \"" sonne-images.js)"
