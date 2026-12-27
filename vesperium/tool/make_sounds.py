"""Makes every sound in assets/audio from nothing but arithmetic.

No recording, sample or library sound is used, so the game owns all of them.
Needs Python with numpy, and ffmpeg with libvorbis on the path:

    python tool/make_sounds.py

The same seeds are used every time, so the result does not change.
"""

import subprocess
import sys
from pathlib import Path

import numpy as np

RATE = 44100
LOOP = 36  # seconds in one round of ambience
OUT = Path(__file__).resolve().parent.parent / 'assets' / 'audio'
TAU = 2 * np.pi

# The scale of the library: D, E, F, G, A, B flat, C.
NOTE = {name: 440 * 2 ** (step / 12) for name, step in {
    'D2': -31, 'A2': -24, 'Bb2': -23, 'C3': -21, 'D3': -19, 'F3': -16,
    'G3': -14, 'A3': -12, 'Bb3': -11, 'C4': -9, 'D4': -7, 'E4': -5,
    'F4': -4, 'G4': -2, 'A4': 0, 'Bb4': 1, 'C5': 3, 'D5': 5, 'E5': 7,
    'F5': 8, 'G5': 10, 'A5': 12, 'D6': 17, 'E6': 19, 'A6': 24}.items()}


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def noise(count, low, high, rng, tilt=0.0):
    """Noise between two frequencies. It joins its own beginning."""
    bins = np.fft.rfftfreq(count, 1 / RATE)
    safe = np.maximum(bins, 1)
    shape = 1 / (1 + (low / safe) ** 4) / (1 + (safe / high) ** 4)
    shape *= (safe / 1000) ** tilt
    shape[0] = 0
    angle = rng.uniform(0, TAU, len(bins))
    sound = np.fft.irfft(shape * np.exp(1j * angle), count)
    return sound / np.sqrt(np.mean(sound ** 2))


def slow(count, waves, rng, depth):
    """A wandering level around 1 that ends where it begins."""
    t = np.arange(count) / count
    total = sum(np.sin(TAU * (w * t + rng.uniform())) / k
                for k, w in enumerate(waves, 1))
    return 1 + depth * total / sum(1 / k for k in range(1, len(waves) + 1))


def room(sound, length, rng, wet=0.35, wrap=False, dark=3800):
    """The sound in a stone room, in stereo."""
    tail = int(length * RATE)
    count = len(sound) if wrap else len(sound) + tail
    fade = 10 ** (-3 * np.arange(tail) / tail)
    sides = []
    for _ in range(2):
        echo = noise(tail, 90, dark, rng, -0.2) * fade
        echo /= np.sqrt(np.sum(echo ** 2))
        wave = np.fft.irfft(
            np.fft.rfft(sound, count) * np.fft.rfft(echo, count), count)
        dry = np.zeros(count)
        dry[:len(sound)] = sound
        sides.append((1 - wet) * dry + wet * wave)
    return np.stack(sides, 1)


def add(track, sound, at, level=1.0):
    """Lays a sound into a round, running over the end into the start."""
    where = (int(at * RATE) + np.arange(len(sound))) % len(track)
    np.add.at(track, where, sound * level)


def bell(pitch, length, soft=1.0, partials=((1, 1), (2.76, .5), (5.4, .22),
                                            (8.93, .08))):
    t = seconds(length)
    sound = sum(level * np.sin(TAU * pitch * ratio * t)
                * np.exp(-t * (3.2 / length) * (1 + ratio * .7))
                for ratio, level in partials if pitch * ratio < 15000)
    return sound * np.minimum(1, t / (0.004 * soft))


def ship_bell(pitch, length):
    return bell(pitch, length, 1, ((.5, .5), (1, 1), (1.19, .55), (1.5, .35),
                                   (2, .6), (2.74, .3), (3.76, .18),
                                   (5.1, .08)))


def string(pitch, length, rise):
    """A bowed or sung note, with a slow start and end."""
    t = seconds(length)
    sway = 0.0025 * np.sin(TAU * 4.6 * t) / 4.6
    sound = sum(np.sin(TAU * pitch * k * (1 + d) * (t + sway)) / k ** 1.3
                for k in range(1, 9) for d in (-.0016, .0014))
    edge = np.clip(np.minimum(t, length - t) / rise, 0, 1)
    return sound * np.sin(edge * np.pi / 2) ** 2


def knock(pitch, length, rng, hard=0.3):
    t = seconds(length)
    body = (np.sin(TAU * pitch * t) * np.exp(-t * 34)
            + .5 * np.sin(TAU * pitch * 2.3 * t) * np.exp(-t * 60))
    click = noise(len(t), 900, 5000, rng) * np.exp(-t * 260) * hard
    return body + click


def whoosh(length, low, high, rng, peak=0.4):
    t = seconds(length)
    x = t / length
    shape = np.where(x < peak, x / peak, (1 - x) / (1 - peak)) ** 1.7
    return noise(len(t), low, high, rng) * shape


def finish(sound, peak):
    sound = sound - sound.mean(axis=0)
    return sound * (peak / np.abs(sound).max())


def round_of(rng, *layers):
    """Joins layers into a round, quietest where it begins again.

    Some phones take a moment to go back to the start. In a breath of quiet
    nobody hears that.
    """
    total = sum(layers)
    if total.ndim == 1:
        total = room(total, 2.5, rng, wrap=True)
    t = seconds(LOOP)
    near = np.minimum(t, LOOP - t)
    breath = 1 - 0.8 * np.exp(-(near / 1.1) ** 2)
    return total * breath[:, None]


# ---------------------------------------------------------------- ambience

COUNT = LOOP * RATE


def empty():
    return np.zeros(COUNT)


def drone(pitches, rng, depth=.35):
    """A low hum. Pitches are nudged so that the round closes."""
    t = np.arange(COUNT) / COUNT
    total = empty()
    for i, pitch in enumerate(pitches):
        for shift in (0, 1 + i):
            waves = round(pitch * LOOP) + shift
            total += (np.sin(TAU * waves * t + rng.uniform(0, TAU))
                      * slow(COUNT, (1 + i, 3 + i), rng, depth))
    return total / (2 * len(pitches))


def chords(steps, length, rise):
    track = empty()
    for i, notes in enumerate(steps):
        for note in notes:
            add(track, string(NOTE[note], length, rise),
                i * LOOP / len(steps), 1 / len(notes))
    return track


def tune(notes, length=5.0):
    track = empty()
    for at, note, level in notes:
        add(track, bell(NOTE[note], length, 2), at, level)
    return track


def title(rng):
    wind = noise(COUNT, 120, 700, rng, -.4) * slow(COUNT, (2, 3, 5), rng, .6)
    return round_of(
        rng, wind * .05,
        chords([('D3', 'A3', 'F4'), ('Bb2', 'F3', 'D4'),
                ('G3', 'D4', 'Bb3'), ('A2', 'E4', 'A3')], 12.5, 4) * .30,
        tune([(3, 'A5', .5), (4.5, 'E5', .4), (6, 'F5', .5), (12, 'D5', .5),
              (13.5, 'F5', .4), (15, 'A5', .5), (16.5, 'G5', .35),
              (21, 'Bb4', .4), (22.5, 'D5', .4), (24, 'G5', .5),
              (28.5, 'E5', .5), (30, 'A4', .4), (31.5, 'D6', .28)]) * .24)


def vestibule(rng):
    rain = noise(COUNT, 900, 6500, rng, -.35) * slow(COUNT, (2, 5, 7), rng, .3)
    low = noise(COUNT, 60, 240, rng, -.5) * slow(COUNT, (1, 3), rng, .5)
    drops = empty()
    for _ in range(420):
        length = rng.uniform(.012, .05)
        t = seconds(length)
        pitch = rng.uniform(1100, 3800)
        add(drops, np.sin(TAU * pitch * (t + 6 * t * t)) * np.exp(-t * 120),
            rng.uniform(0, LOOP), rng.uniform(.1, 1) ** 2)
    wood = empty()
    for at in (9.3, 23.8):
        add(wood, whoosh(1.6, 110, 420, rng, .7), at)
    return round_of(rng, rain * .10, low * .06, drops * .16, wood * .03,
                    drone((NOTE['D2'], NOTE['A2']), rng) * .08)


def reading_room(rng):
    air = noise(COUNT, 90, 500, rng, -.6) * slow(COUNT, (1, 2, 5), rng, .4)
    whisper = empty()
    for _ in range(46):
        add(whisper, whoosh(rng.uniform(.08, .3), 1800, 5200, rng),
            rng.uniform(2, LOOP - 2), rng.uniform(.1, .6))
    pages = empty()
    for at in (7.1, 17.6, 28.9):
        add(pages, whoosh(.55, 1200, 7000, rng, .3), at)
    return round_of(
        rng, air * .06, whisper * .018, pages * .035,
        chords([('D3', 'A3', 'E4'), ('C3', 'G3', 'D4'),
                ('Bb2', 'F3', 'C4')], 16, 6) * .16)


def catalogue_room(rng):
    tube = noise(COUNT, 260, 620, rng) * slow(COUNT, (2, 5, 9), rng, .7)
    pipe = noise(COUNT, 1180, 1320, rng) * slow(COUNT, (3, 4, 7), rng, .9)
    runs = empty()
    for at in (6.2, 20.4):
        add(runs, whoosh(2.8, 300, 1700, rng, .8), at)
        add(runs, knock(92, .4, rng) * 3, at + 2.5)
    drawers = empty()
    for at in (13.1, 13.35, 29.6):
        add(drawers, knock(210, .25, rng, .6), at, .6)
    return round_of(rng, tube * .05, pipe * .012, runs * .045, drawers * .06,
                    drone((NOTE['G3'] / 4, NOTE['D3'] / 2), rng) * .10)


def bindery(rng):
    fire = noise(COUNT, 70, 420, rng, -.4) * slow(COUNT, (7, 11, 17), rng, .5)
    crackle = empty()
    for _ in range(330):
        length = rng.uniform(.003, .02)
        t = seconds(length)
        add(crackle, noise(len(t), 900, 7000, rng) * np.exp(-t * 300),
            rng.uniform(0, LOOP), rng.exponential(.35))
    return round_of(
        rng, fire * .075, crackle * .06,
        chords([('D3', 'F3', 'A3'), ('G3', 'Bb3', 'D4')], 20, 7) * .11)


def study(rng):
    sand = noise(COUNT, 3200, 8000, rng) * slow(COUNT, (3, 5, 8), rng, .5)
    hull = empty()
    for at in (5.5, 15.2, 26.4):
        length = rng.uniform(1.4, 2.2)
        t = seconds(length)
        creak = np.sin(TAU * (74 * t + 5 * np.sin(TAU * .9 * t)))
        grain = np.maximum(0, np.sin(TAU * rng.uniform(19, 26) * t)) ** 6
        add(hull, (creak + .5 * np.sin(TAU * 310 * t)) * grain * np.sin(np.pi * t / length), at)
    return round_of(
        rng, sand * .008, hull * .10,
        drone((NOTE['A2'], NOTE['F3'], NOTE['E4']), rng, .6) * .10,
        tune([(10, 'E6', .4), (11.2, 'A5', .3), (24, 'F5', .3),
              (31, 'E5', .3)], 7) * .07)


def seventh_floor(rng):
    deep = noise(COUNT, 40, 170, rng, -.4) * slow(COUNT, (1, 2, 3), rng, .7)
    glass = empty()
    for note in ('A5', 'E5', 'D6', 'A6', 'F5'):
        glass += (drone((NOTE[note],), rng, 0)
                  * np.clip(slow(COUNT, (2, 3, 7), rng, 1.6) - 1, 0, 2))
    far = empty()
    for at in (12, 27):
        add(far, ship_bell(NOTE['D4'], 7), at)
    return round_of(
        rng, deep * .10, glass * .035, far * .035,
        chords([('D3', 'A3', 'E4'), ('Bb2', 'F3', 'E4')], 21, 8) * .17)


def ending(rng):
    return round_of(
        rng,
        chords([('D3', 'A3', 'F4'), ('F3', 'C4', 'A4'), ('G3', 'D4', 'Bb4'),
                ('D3', 'A3', 'D4', 'F4')], 12.5, 4) * .34,
        tune([(3, 'D5', .5), (4.5, 'F5', .4), (6, 'A5', .5), (12, 'C5', .5),
              (13.5, 'E5', .4), (15, 'A5', .5), (21, 'G5', .5),
              (22.5, 'F5', .4), (24, 'D5', .5), (30, 'A4', .4),
              (31.5, 'D5', .4), (32.2, 'A5', .3)], 6) * .24)


AMBIENCE = {f.__name__: f for f in (
    title, vestibule, reading_room, catalogue_room, bindery, study,
    seventh_floor, ending)}

# ----------------------------------------------------------------- effects


def several(length, *parts):
    track = np.zeros(int(length * RATE))
    for at, sound, level in parts:
        start = int(at * RATE)
        end = min(len(track), start + len(sound))
        track[start:end] += sound[:end - start] * level
    return track


def scratch(length, strokes, rng):
    t = seconds(length)
    pen = noise(len(t), 2400, 7500, rng)
    return pen * np.abs(np.sin(np.pi * strokes * t / length)) ** .6 \
        * np.sin(np.pi * t / length) ** .4


def effects(rng):
    n = NOTE
    creak_t = seconds(.55)
    creak = (np.sin(TAU * (120 * creak_t + 70 * creak_t ** 2))
             * np.maximum(0, np.sin(TAU * 31 * creak_t)) ** 5
             * np.sin(np.pi * creak_t / .55))
    pluck = seconds(1.6)
    slide = np.sin(TAU * (n['A4'] * pluck + 40 * (1 - np.exp(-pluck * 5)))) \
        * np.exp(-pluck * 3.4)
    return {
        # name: (sound, seconds of echo, share of echo, loudest point)
        'press': (several(.12, (0, knock(520, .1, rng, .5), .6),
                          (0, bell(n['A6'], .1), .1)), .5, .2, .24),
        'page': (several(.5, (0, whoosh(.42, 1300, 8000, rng, .35), 1),
                         (.3, whoosh(.14, 700, 3500, rng, .2), .8)),
                 .5, .15, .3),
        'satchel': (several(.5, (0, whoosh(.32, 160, 1100, rng), 1),
                            (.27, knock(900, .12, rng, 1), .8)), .4, .15, .4),
        'close': (several(.35, (0, whoosh(.2, 500, 3000, rng, .7), .6),
                          (.17, knock(150, .18, rng, .2), 1.6)), .4, .15, .3),
        'door': (several(1.1, (0, creak, .8),
                         (.62, knock(118, .45, rng, .25), 3)), 2.2, .35, .6),
        'locked': (several(.5, (0, knock(180, .16, rng, .9), 1),
                           (.15, knock(165, .16, rng, .9), .9),
                           (.24, knock(1450, .08, rng, .6), .3)), .8, .2, .5),
        'found': (several(2, (0, bell(n['D5'], 1.4), .7),
                          (.1, bell(n['A5'], 1.4), .7),
                          (.2, bell(n['E6'], 1.6), .6)), 2, .4, .42),
        'noted': (several(1.3, (0, scratch(.36, 3, rng), .16),
                          (.3, bell(n['A5'], 1), .5)), 1.4, .3, .34),
        'move': (knock(340, .14, rng, .8), .4, .15, .36),
        'lamp': (several(.8, (0, whoosh(.3, 900, 6000, rng, .15), .35),
                         (.06, bell(n['D5'], .7, 6), .5)), 1, .3, .36),
        'wrong': (several(.5, (0, knock(196, .3, rng, .15), 1),
                          (.17, knock(165, .3, rng, .15), .9)), .9, .25, .5),
        'solved': (several(3.2, (0, bell(n['D5'], 2), .6),
                           (.16, bell(n['F5'], 2), .6),
                           (.32, bell(n['A5'], 2), .6),
                           (.48, bell(n['E6'], 2.4), .55),
                           (.7, bell(n['D6'], 2.4), .7),
                           (.7, bell(n['D4'], 2.4), .7)), 2.8, .42, .56),
        'thread': (slide, 1.4, .35, .4),
        'pen': (scratch(1.1, 7, rng), .5, .15, .24),
        'bell': (ship_bell(n['D4'], 6), 3.2, .4, .62),
        'step': (several(.3, (0, knock(128, .22, rng, .1), 1)), .8, .3, .34),
    }


def save(sound, path, quality):
    path.parent.mkdir(parents=True, exist_ok=True)
    data = (np.clip(sound, -1, 1) * 32767).astype('<i2').tobytes()
    channels = 1 if sound.ndim == 1 else sound.shape[1]
    subprocess.run(
        ['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(RATE),
         '-ac', str(channels), '-i', '-', '-c:a', 'libvorbis',
         '-q:a', str(quality), '-map_metadata', '-1', '-fflags', '+bitexact',
         '-flags', '+bitexact', str(path)],
        input=data, check=True)


def main():
    for i, (name, make) in enumerate(AMBIENCE.items()):
        sound = make(np.random.default_rng(100 + i))
        level = np.sqrt(np.mean(sound ** 2))
        sound = sound * (0.075 / level)
        sound = finish(sound, min(.7, np.abs(sound).max()))
        save(sound, OUT / 'ambience' / f'{name}.ogg', 1)
    rng = np.random.default_rng(7)
    for name, (sound, echo, wet, peak) in effects(rng).items():
        whole = room(sound, echo, rng, wet).mean(axis=1)
        last = int(.03 * RATE)
        whole[:60] *= np.linspace(0, 1, 60)
        whole[-last:] *= np.linspace(1, 0, last)
        save(finish(whole, peak), OUT / 'effects' / f'{name}.ogg', 2)


if __name__ == '__main__':
    sys.exit(main())
