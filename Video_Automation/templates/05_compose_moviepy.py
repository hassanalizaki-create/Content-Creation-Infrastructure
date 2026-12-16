#!/usr/bin/env python3
"""05 — تجميع مشاهد + تعليق صوتي + لوجو في فيديو واحد (MoviePy).

الاستخدام:
  python Video_Automation/templates/05_compose_moviepy.py \
      --clips project/clips --audio project/voice.wav --logo logo.png \
      --out output/final.mp4

  --clips  مجلد فيه مقاطع mp4 بترتيب أبجدي (01.mp4, 02.mp4, ...)
  --audio  تعليق صوتي (اختياري: لو مش موجود بيستخدم صوت المقاطع)
  --logo   صورة لوجو شفافة (اختياري) — بتظهر فوق طول الفيديو
  --size   المقاس النهائي، افتراضي 1080x1920
"""
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path


def load_moviepy():
    try:
        from moviepy import (AudioFileClip, CompositeVideoClip, ImageClip,
                             VideoFileClip, concatenate_videoclips)
        return dict(AudioFileClip=AudioFileClip, CompositeVideoClip=CompositeVideoClip,
                    ImageClip=ImageClip, VideoFileClip=VideoFileClip,
                    concatenate_videoclips=concatenate_videoclips)
    except ImportError:
        pass
    try:
        from moviepy.editor import (AudioFileClip, CompositeVideoClip,  # type: ignore
                                    ImageClip, VideoFileClip, concatenate_videoclips)
        return dict(AudioFileClip=AudioFileClip, CompositeVideoClip=CompositeVideoClip,
                    ImageClip=ImageClip, VideoFileClip=VideoFileClip,
                    concatenate_videoclips=concatenate_videoclips)
    except ImportError:
        sys.exit("محتاج MoviePy: pip install moviepy")


def fit(clip, size):
    """تحجيم وقص في النص لمقاس ثابت."""
    w, h = size
    if hasattr(clip, "resized"):
        clip = clip.resized(height=h)
        if clip.w < w:
            clip = clip.resized(width=w)
    else:  # MoviePy 1.x
        clip = clip.resize(height=h)
        if clip.w < w:
            clip = clip.resize(width=w)
    x = (clip.w - w) / 2
    y = (clip.h - h) / 2
    if hasattr(clip, "cropped"):
        return clip.cropped(x_center=clip.w / 2, y_center=clip.h / 2, width=w, height=h)
    return clip.crop(x_center=clip.w / 2, y_center=clip.h / 2, width=w, height=h)


def main() -> int:
    ap = argparse.ArgumentParser(description="تجميع فيديو من مشاهد + صوت + لوجو")
    ap.add_argument("--clips", required=True, help="مجلد المقاطع")
    ap.add_argument("--audio", help="ملف التعليق الصوتي")
    ap.add_argument("--logo", help="صورة اللوجو (PNG شفافة)")
    ap.add_argument("--out", default="output/final.mp4")
    ap.add_argument("--size", default="1080x1920")
    args = ap.parse_args()

    mp = load_moviepy()
    w, h = (int(x) for x in args.size.lower().split("x"))

    files = sorted(p for p in Path(args.clips).iterdir()
                   if p.suffix.lower() in {".mp4", ".mov", ".mkv", ".webm"})
    if not files:
        sys.exit(f"مفيش مقاطع في {args.clips}")

    clips = [fit(mp["VideoFileClip"](str(f)), (w, h)) for f in files]
    video = mp["concatenate_videoclips"](clips, method="compose")

    if args.audio:
        audio = mp["AudioFileClip"](args.audio)
        if audio.duration < video.duration:
            print(f"تنبيه: الصوت ({audio.duration:.1f}s) أقصر من الفيديو "
                  f"({video.duration:.1f}s) — الفيديو هيتقص على طول الصوت", file=sys.stderr)
        video = video.with_audio(audio) if hasattr(video, "with_audio") else video.set_audio(audio)
        if audio.duration < video.duration:
            video = video.subclipped(0, audio.duration) if hasattr(video, "subclipped") else video.subclip(0, audio.duration)

    if args.logo and os.path.exists(args.logo):
        logo = mp["ImageClip"](args.logo).with_duration(video.duration) \
            if hasattr(mp["ImageClip"](args.logo), "with_duration") else mp["ImageClip"](args.logo).set_duration(video.duration)
        logo = logo.resized(width=int(w * 0.18)) if hasattr(logo, "resized") else logo.resize(width=int(w * 0.18))
        logo = logo.with_position(("right", "top")) if hasattr(logo, "with_position") else logo.set_position(("right", "top"))
        video = mp["CompositeVideoClip"]([video, logo])

    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    video.write_videofile(args.out, fps=30, codec="libx264", audio_codec="aac",
                          preset="medium", threads=4)
    print(f"تم: {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
