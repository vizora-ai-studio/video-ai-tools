#!/bin/bash
# تحريك صورة إلى فيديو بدون علامة مائية. يعمل على أي جهاز فيه ffmpeg.
# الاستخدام: bash scripts/animate.sh صورة.jpg مخرج.mp4 [المؤثر] [الثواني] [العرض] [الارتفاع] [الإطارات]
# المؤثرات: zoom_in zoom_out pan_left pan_right pan_up pan_down
IN="$1"; OUT="$2"; FX="${3:-zoom_in}"; SEC="${4:-5}"; W="${5:-1080}"; H="${6:-1920}"; FPS="${7:-30}"
FR=$((SEC*FPS))
BW=$((W*2)); BH=$((H*2))
case "$FX" in
 zoom_in)  Z="min(zoom+0.0012,1.35)"; X="iw/2-(iw/zoom/2)"; Y="ih/2-(ih/zoom/2)";;
 zoom_out) Z="if(eq(on,1),1.35,max(zoom-0.0012,1.0))"; X="iw/2-(iw/zoom/2)"; Y="ih/2-(ih/zoom/2)";;
 pan_left) Z="1.25"; X="(iw-iw/zoom)*(1-on/$FR)"; Y="ih/2-(ih/zoom/2)";;
 pan_right) Z="1.25"; X="(iw-iw/zoom)*(on/$FR)"; Y="ih/2-(ih/zoom/2)";;
 pan_up)   Z="1.25"; X="iw/2-(iw/zoom/2)"; Y="(ih-ih/zoom)*(1-on/$FR)";;
 pan_down) Z="1.25"; X="iw/2-(iw/zoom/2)"; Y="(ih-ih/zoom)*(on/$FR)";;
 *) echo "مؤثر غير معروف: $FX"; exit 1;;
esac
ffmpeg -y -loglevel error -i "$IN" -vf "scale=${BW}:${BH}:force_original_aspect_ratio=increase,crop=${BW}:${BH},zoompan=z='${Z}':x='${X}':y='${Y}':d=${FR}:s=${W}x${H}:fps=${FPS},format=yuv420p" -t "$SEC" -c:v libx264 -crf 20 -movflags +faststart "$OUT"
echo "تم: $OUT"
