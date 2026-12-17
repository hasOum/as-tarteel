"""Writes one calendar file per reminder, language and time (every 5 minutes) into OUT/cal/<lang>/<id>-<HHMM>.ics.

Each file is a daily repeating event with an alert, in the phone's local time. The web version links to these
files so that iPhone users can add daily reminders to their Calendar (web pages can't send notifications there).
Usage: python3 tools/calendar/make_ics.py build/web https://hasoum.github.io/as-tarteel/
"""
import json
import os
import sys

out, app_url = sys.argv[1], sys.argv[2]
ids = {
    "fajr": ("remFajr", "remBody"),
    "dhuhr": ("remDhuhr", "remBody"),
    "asr": ("remAsr", "remBody"),
    "maghrib": ("remMaghrib", "remBody"),
    "night": ("remNight", "remBody"),
    "adhkarMorning": ("remAdhkarMorning", "remBodyAdhkar"),
    "adhkarEvening": ("remAdhkarEvening", "remBodyAdhkar"),
    "wird": ("remWird", "remBodyWird"),
}


def esc(s):
    return s.replace("\\", "\\\\").replace(";", "\\;").replace(",", "\\,").replace("\n", "\\n")


count = 0
for lang in ("en", "ar"):
    arb = json.load(open(f"lib/l10n/app_{lang}.arb", encoding="utf-8"))
    folder = os.path.join(out, "cal", lang)
    os.makedirs(folder, exist_ok=True)
    for rid, (key, body_key) in ids.items():
        title, body = arb[key], arb[body_key]
        for m in range(0, 24 * 60, 5):
            hhmm = f"{m // 60:02d}{m % 60:02d}"
            lines = [
                "BEGIN:VCALENDAR",
                "VERSION:2.0",
                "PRODID:-//As Tarteel//Reminders//EN",
                "CALSCALE:GREGORIAN",
                "METHOD:PUBLISH",
                "BEGIN:VEVENT",
                f"UID:as-tarteel-{rid}-{hhmm}-{lang}",
                "DTSTAMP:20261215T000000Z",
                f"DTSTART:20261216T{hhmm}00",
                "DURATION:PT10M",
                "RRULE:FREQ=DAILY",
                f"SUMMARY:{esc(title)}",
                f"DESCRIPTION:{esc(body)} {app_url}",
                f"URL:{app_url}",
                "BEGIN:VALARM",
                "ACTION:DISPLAY",
                f"DESCRIPTION:{esc(title)}",
                "TRIGGER:PT0M",
                "END:VALARM",
                "END:VEVENT",
                "END:VCALENDAR",
            ]
            with open(os.path.join(folder, f"{rid}-{hhmm}.ics"), "w", encoding="utf-8", newline="") as f:
                f.write("\r\n".join(lines) + "\r\n")
            count += 1
print("calendar files:", count)
