import io
import json
import secrets
import subprocess
import sys
import time
import wave
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import numpy as np


ROOT = Path(__file__).resolve().parents[1]
MUSIC = ROOT / "Altale.mp3"
CHART = ROOT / "godot-line/[Scenes]/Altale/turns.json"
TAKES = ROOT / "chart/coda-takes/full"
FLASH = TAKES.parent / "clock-flash.json"
RATE = 48000


def prepare():
    audio = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", str(MUSIC),
        "-ar", str(RATE), "-ac", "2", "-f", "s16le", "pipe:1",
    ])
    output = io.BytesIO()
    with wave.open(output, "wb") as stream:
        stream.setparams((2, 2, RATE, 0, "NONE", "NONE"))
        stream.writeframes(audio)
    mono = np.frombuffer(audio, "<i2").reshape(-1, 2).mean(axis=1) / 32768
    samples = mono[:len(mono) // 2 * 2].reshape(-1, 2).mean(axis=1)
    chart = json.loads(CHART.read_text(encoding="utf-8"))
    return output.getvalue(), {
        "lead": 0, "start": 0, "end": round(len(mono) * 1000 / RATE),
        "chart": chart,
        "grid": rhythm_grid(attacks(samples), set(chart)),
    }


def attacks(samples):
    width = 768
    frames = np.lib.stride_tricks.sliding_window_view(samples, width)[::48]
    window = np.hanning(width)
    piano, broadband = [], []
    for offset in range(0, len(frames), 512):
        power = np.abs(np.fft.rfft(frames[offset:offset + 515] * window))
        spectrum = np.log1p(8 * power[:, 2:300]).astype(np.float32)
        delta = np.maximum(0, spectrum[3:] - spectrum[:-3])
        piano.append(delta[:, :82].mean(axis=1))
        broadband.append(delta.mean(axis=1))
    peaks = local_peaks(np.concatenate(piano), 1.44)
    peaks.extend(local_peaks(np.concatenate(broadband), 1.65))
    result = []
    for peak in sorted(peaks, key=lambda item: -item[1]):
        if all(abs(peak[0] - other[0]) > 48 for other in result):
            result.append(peak)
    return sorted(result)


def local_peaks(flux, threshold):
    flux = np.convolve(flux, [.15, .2, .3, .2, .15], "same")
    candidates = []
    for index in range(25, len(flux) - 25):
        strength = flux[index]
        if strength < .007 or strength < flux[index - 25:index + 26].max():
            continue
        neighborhood = flux[max(0, index - 180):index + 180]
        baseline = np.median(neighborhood)
        if strength < threshold * baseline:
            continue
        stamp = 16 + index * 2 + 3
        candidates.append([stamp, round(float(strength / (baseline + .007)), 2)])
    return candidates


def rhythm_grid(peaks, reviewed):
    grid = []
    for start, end, pulse in [(0, 124000, 180), (124010, 144000, 166.08)]:
        for tick in range(round((end - start) * pulse / 10000)):
            stamp = start + round(tick * 10000 / pulse)
            if tick % 2 and tick % 3:
                continue
            supported = any(abs(attack - stamp) <= 28 for attack, strength in peaks)
            if tick % 6 == 0 or supported or stamp in reviewed or tick % 18 in (9, 16):
                grid.append([stamp, tick % 6 == 0, supported])
    return grid


def align(raw, grid, radius, prior, span):
    paths = {None: (0, [])}
    for index, tap in enumerate(raw):
        editable = span[0] <= tap <= span[1] if span else tap not in prior
        choices = {prior.get(tap, tap): 0}
        if editable:
            choices = {tap: radius + 50}
            for stamp, primary, supported in grid:
                if abs(stamp - tap) <= radius:
                    choices[stamp] = abs(stamp - tap) + (0 if supported else 25) + (0 if primary else 8)
        gap = tap - raw[index - 1] if index else 0
        next_paths = {}
        for stamp, cost in choices.items():
            options = [(score + cost + .35 * abs(stamp - last - gap)
                        + (1000 if stamp - last < min(90, gap) else 0), path)
                       for last, (score, path) in paths.items()
                       if last is not None and stamp > last]
            if not index:
                options = [(cost, [])]
            if options:
                score, path = min(options)
                next_paths[stamp] = score, path + [stamp]
        paths = next_paths
    return min(paths.values())[1] if paths else raw.copy()


def preview(item, grid, parent):
    prior = dict(zip(parent["raw_ms"], parent["snapped_ms"]))
    if item.get("alignment") != "grid-v1":
        item["radius_ms"] = 120
    item["snapped_ms"] = align(item["raw_ms"], grid, item["radius_ms"], prior, item.get("span"))
    item["alignment"] = "grid-v1"


def main():
    if not MUSIC.is_file():
        raise SystemExit("Coda needs a local Altale.mp3 next to Coda.cmd.")
    audio, data = prepare()
    game = {"raw_ms": data["chart"], "snapped_ms": data["chart"]}

    def read_take(number, cache):
        if type(number) != int or not 0 < number <= 9999999999999:
            return game
        if number not in cache:
            path = TAKES / f"take-{number}.json"
            if not path.is_file():
                return game
            item = json.loads(path.read_text(encoding="utf-8"))
            cache[number] = game
            if item.get("span") and item.get("alignment") != "grid-v1":
                preview(item, data["grid"], read_take(item.get("parent_id"), cache))
            cache[number] = item
        return cache[number]
    token = secrets.token_hex(16)
    assets = {
        "/": ("text/html; charset=utf-8", Path(__file__).with_suffix(".html").read_bytes()),
        "/audio": ("audio/wav", audio),
        "/ping": ("application/json", b"{}"),
    }
    activity = time.monotonic()

    class Studio(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def reply(self, body, mime="application/json"):
            nonlocal activity
            activity = time.monotonic()
            self.send_response(200)
            self.send_header("Content-Type", mime)
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.send_header("X-Frame-Options", "DENY")
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            path = self.path.removeprefix("/" + token)
            if self.path == path or path not in assets and path != "/data":
                self.send_error(404)
                return
            if path == "/data":
                previous = []
                cache = {}
                for file in sorted(TAKES.glob("take-*.json"))[-20:]:
                    item = read_take(int(file.stem[5:]), cache)
                    if item["raw_ms"]:
                        previous.append(item)
                tails = [json.loads(file.read_text(encoding="utf-8"))
                         for file in sorted((ROOT / "chart/coda-takes").glob("take-*.json"))[-20:]]
                cue = json.loads(FLASH.read_text(encoding="utf-8")) if FLASH.exists() else None
                self.reply(json.dumps(dict(data, previous=previous, tails=tails, cue=cue)).encode())
                return
            mime, body = assets[path]
            self.reply(body, mime)

        def do_POST(self):
            if self.headers.get("Origin") != origin or self.path not in (f"/{token}/save", f"/{token}/flash"):
                return self.send_error(403)
            try:
                size = int(self.headers["Content-Length"])
                if not 0 < size <= 32768:
                    raise ValueError
                payload = json.loads(self.rfile.read(size))
                if self.path.endswith("/flash"):
                    cue = payload["cue"]
                    if type(cue) != int or not 0 <= cue < data["end"]:
                        raise ValueError
                    FLASH.parent.mkdir(parents=True, exist_ok=True)
                    FLASH.write_text(json.dumps(cue), encoding="utf-8")
                    self.reply(b"{}")
                    return
                number, raw, radius = payload["take"], payload["raw"], payload["radius"]
                span = payload.get("span")
                if span is not None and (not isinstance(span, list) or len(span) != 2 or
                                         not all(type(tap) == int and tap in raw for tap in span) or span[0] > span[1]):
                    raise ValueError
                if type(number) != int or not 1 <= number <= 9999999999999 or radius not in (0, 40, 70, 100, 120):
                    raise ValueError
                if not isinstance(raw, list) or len(raw) > 1500 or not all(
                    type(tap) == int and 0 <= tap < data["end"] for tap in raw
                ) or raw != sorted(set(raw)):
                    raise ValueError
            except (ValueError, TypeError, KeyError):
                return self.send_error(400)
            saved = {"take": number, "parent_id": payload.get("parent"), "start_ms": 0, "end_ms": data["end"],
                     "raw_ms": raw, "radius_ms": radius, "alignment": "grid-v1"}
            if span:
                saved["span"] = span
            parent = read_take(saved["parent_id"], {})
            preview(saved, data["grid"], parent)
            if not span and set(raw) < set(parent["raw_ms"]):
                saved["reviewed"] = True
            if isinstance(payload.get("title"), str):
                saved["title"] = payload["title"][:48]
            if raw:
                TAKES.mkdir(parents=True, exist_ok=True)
                path = TAKES / f"take-{number}.json"
                temporary = path.with_suffix(".tmp")
                temporary.write_text(json.dumps(saved, indent=2), encoding="utf-8")
                temporary.replace(path)
                saved["file"] = path.name
            self.reply(json.dumps(saved).encode())

    with ThreadingHTTPServer(("127.0.0.1", 0), Studio) as server:
        origin = f"http://127.0.0.1:{server.server_port}"
        address = f"{origin}/{token}/"
        print(address, flush=True)
        webbrowser.open(address + ("#flash" if "--flash" in sys.argv else ""))
        server.timeout = 2
        while time.monotonic() - activity < 300:
            server.handle_request()


if __name__ == "__main__":
    main()
