"""Phosphor Arcade. Run with python3 -IB arcade.py."""

import curses
import math
import random
import runpy
import time
from dataclasses import dataclass
from pathlib import Path

WIDTH, HEIGHT = 60, 22
LANES = (7, 18, 29, 40, 51)
SHIP_Y = 16
GREEN, MINT, DIM, AMBER, CYAN, PINK, RED = range(1, 8)
ROCK = (" /##\\ ", "(#%o#)", " \\##/ ")
ORBIT = (
    "  ___   ____   ____   ___  _____ ",
    " / _ \\ |  _ \\ | __ ) |_ _||_   _|",
    "| | | || |_) ||  _ \\  | |   | |  ",
    "| |_| ||  _ < | |_) | | |   | |  ",
    " \\___/ |_| \\_\\|____/ |___|  |_|  ",
)
SNAKE = (
    " ____   _   _     _     _  __ _____ ",
    "/ ___| | \\ | |   / \\   | |/ /| ____|",
    "\\___ \\ |  \\| |  / _ \\  | ' / |  _|  ",
    " ___) || |\\  | / ___ \\ | . \\ | |___ ",
    "|____/ |_| \\_|/_/   \\_\\|_|\\_\\|_____|",
)


def palette():
    if not curses.has_colors():
        return
    inks = (46, 156, 22, 221, 51, 205, 203) if curses.COLORS >= 256 else (2, 7, 2, 3, 6, 5, 1)
    for pair, ink in enumerate(inks, 1):
        curses.init_pair(pair, ink, curses.COLOR_BLACK)


class Display:
    """Center the same playing field in every popup, clipping at its edges."""

    def __init__(self, screen):
        self.screen = screen
        rows, cols = screen.getmaxyx()
        self.top = (rows - HEIGHT) // 2
        self.left = (cols - WIDTH) // 2

    def put(self, x, y, text, ink=GREEN, style=0):
        if not 0 <= y < HEIGHT or x >= WIDTH:
            return
        if x < 0:
            text, x = text[-x:], 0
        color = curses.color_pair(ink) if curses.has_colors() else 0
        if text:
            self.screen.addnstr(self.top + y, self.left + x, text, WIDTH - x, color | style)

    def center(self, y, text, ink=GREEN, style=0):
        self.put((WIDTH - len(text)) // 2, y, text, ink, style)


@dataclass
class Object:
    x: int
    y: float
    crystal: bool = False


class Orbit:
    def __init__(self):
        self.lane = self.gap = 2
        self.x = float(LANES[self.lane])
        self.hull, self.energy = 3, 2
        self.distance = self.bonus = 0
        self.boost = self.shield = self.flash = self.death = 0
        self.message = ""
        self.objects = []
        self.next_wave = 0
        self.paused = False

    @property
    def level(self):
        return 1 + int(self.distance // 85)

    @property
    def score(self):
        return int(self.distance * 10) + self.bonus

    def key(self, key):
        if key == "p":
            self.paused = not self.paused
        elif not self.paused:
            if key in ("KEY_LEFT", "a", "h"):
                self.lane = max(0, self.lane - 1)
            elif key in ("KEY_RIGHT", "d", "l"):
                self.lane = min(len(LANES) - 1, self.lane + 1)
            elif key == " " and self.energy and not self.boost:
                self.energy -= 1
                self.boost = 1.35

    def wave(self):
        # Leave a corridor that moves at most one lane between waves.
        self.gap = random.choice([i for i in range(len(LANES)) if abs(i - self.gap) <= 1])
        lanes = [x for x in LANES if x != LANES[self.gap]]
        count = random.randint(1, min(4, 2 + self.level // 2))
        for x in random.sample(lanes, count):
            self.objects.append(Object(x + random.randint(-2, 2), -1))
        if random.random() < 0.42:
            self.objects.append(Object(LANES[self.gap], -1, True))
        self.next_wave = self.distance + random.randint(9, 12)

    def award(self, points, message):
        self.bonus += points
        self.message, self.flash = message, 0.65

    def update(self, dt):
        if self.paused:
            return
        if not self.hull:
            self.death += dt
            return
        self.boost = max(0, self.boost - dt)
        self.shield = max(0, self.shield - dt)
        self.flash = max(0, self.flash - dt)
        self.x += max(-80 * dt, min(80 * dt, LANES[self.lane] - self.x))
        travel = min(14, 5 + self.level) * dt * (1.7 if self.boost else 1)
        self.distance += travel
        if self.distance >= self.next_wave:
            self.wave()

        remaining = []
        for obj in self.objects:
            before = obj.y
            obj.y += travel
            dx = abs(obj.x - self.x)
            if obj.crystal:
                if dx <= 5 and abs(obj.y - SHIP_Y) <= 1:
                    self.energy = min(3, self.energy + 1)
                    self.award(50, "ION +50")
                    continue
            elif dx < 7 and abs(obj.y - SHIP_Y) <= 2:
                if self.boost:
                    self.award(100, "SMASH +100")
                elif not self.shield:
                    self.hull -= 1
                    self.shield = 1.5
                    self.award(0, "HULL HIT")
                continue
            elif before <= SHIP_Y + 2 < obj.y and 7 <= dx <= 10 and not self.shield:
                self.award(25, "CLOSE +25")
            if obj.y < HEIGHT:
                remaining.append(obj)
        self.objects = remaining


def stars(view, distance, warp=False):
    for i in range(48):
        speed = (0.18, 0.38, 0.8)[i % 3]
        y = int(i * 7.37 + distance * speed) % 19 + 1
        x = (i * 37 + i * i * 3) % WIDTH
        if warp and i % 3 == 2:
            view.put(x, y, "|", CYAN)
            view.put(x, y - 1, ":", DIM)
        else:
            view.put(x, y, "..+"[i % 3], DIM)


def ship(view, x, y, face, color, thrust):
    view.put(x - 2, y - 2, "/\\_/\\", color)
    view.put(x - 3, y - 1, f"( {face} )", MINT)
    view.put(x - 5, y, "(_[o]_[o]_)", color, curses.A_BOLD)
    view.put(x - 3, y + 1, "'-----'", color)
    view.put(x - 2, y + 2, thrust, CYAN if color == CYAN else DIM)


def draw_game(view, game, best):
    stars(view, game.distance, game.boost)
    for obj in game.objects:
        y = round(obj.y)
        if obj.crystal:
            view.put(obj.x - 1, y, "<*>", CYAN, curses.A_BOLD)
        else:
            for i, line in enumerate(ROCK):
                view.put(obj.x - 3, y + i - 1, line, AMBER if i == 1 else RED)

    x = round(game.x)
    if game.hull:
        color = CYAN if game.boost else RED if game.shield else GREEN
        face = ">.<" if game.shield else "^.^" if game.flash else "o.o"
        ship(view, x, SHIP_Y, face, color, "| | |" if game.boost else ".   .")
        if game.boost:
            view.put(x - 6, SHIP_Y, "{", CYAN)
            view.put(x + 6, SHIP_Y, "}", CYAN)
        if game.flash:
            view.center(2, game.message, PINK)
    else:
        for i in range(24):
            radius = game.death * (9 + i % 5 * 3)
            if radius < 15:
                view.put(x + round(math.cos(i) * radius * 2),
                         SHIP_Y + round(math.sin(i) * radius), "*+."[i % 3], AMBER if i % 2 else RED)
        view.center(8, "  SIGNAL LOST  ", RED, curses.A_REVERSE)
        view.center(10, f"SCORE {game.score:05}   BEST {best:05}", MINT)

    view.put(0, 0, f" ORBIT   {game.score:05}    LV {game.level:02}".ljust(WIDTH), MINT)
    view.put(30, 0, "HULL " + ("+" * game.hull).ljust(3, "-"), GREEN if game.hull > 1 else RED)
    view.put(43, 0, "BOOST [" + ("#" * game.energy).ljust(3, ".") + "]", CYAN)
    view.put(0, 20, "-" * WIDTH, DIM)
    if game.paused:
        view.center(9, "  PAUSED  ", MINT, curses.A_REVERSE)
    hint = "H/L steer   SPACE boost   P pause   Q menu"
    if game.paused:
        hint = "P resume   Q menu"
    elif not game.hull:
        hint = "R retry   Q menu"
    view.center(21, hint, GREEN)


def menu(view, selected, elapsed):
    stars(view, elapsed * 3)
    view.center(1, "[ P H O S P H O R   /   A R C A D E ]", CYAN)
    for i, line in enumerate(SNAKE if selected else ORBIT):
        view.center(3 + i, line, MINT if i == int(elapsed * 4) % 14 else GREEN)
    ship(view, 29 + round(4 * math.sin(elapsed * 2)), 11,
         "-.-" if elapsed % 4 < 0.16 else "o.o", GREEN, ".   .")
    for i, label in enumerate(("1  ORBIT", "2  SNAKE")):
        view.center(15 + i, f"  {label}  ", MINT if selected == i else GREEN,
                    curses.A_REVERSE if selected == i else 0)
    view.center(18, "Dodge rocks. Collect <*>. Boost through danger." if not selected
                else "Eat the amber diamonds. Avoid walls and your tail.", CYAN)
    view.center(21, "J/K select   ENTER play   Q exit", GREEN)


def main(screen):
    curses.curs_set(0)
    if hasattr(curses, "set_escdelay"):
        curses.set_escdelay(35)
    palette()
    selected = best = 0
    game = None
    last = time.monotonic()
    while True:
        now = time.monotonic()
        dt, last = min(now - last, 0.05), now
        screen.erase()
        view = Display(screen)
        small = view.top < 0 or view.left < 1
        if small:
            if game and game.hull:
                game.paused = True
            screen.addnstr(0, 0, "Need 62 x 22. Q exits.", max(0, screen.getmaxyx()[1] - 1))
        elif game:
            game.update(dt)
            best = max(best, game.score)
            draw_game(view, game, best)
        else:
            menu(view, selected, now)

        idle = small or (game and (game.paused or game.death > 2))
        screen.timeout(-1 if idle else 33)
        try:
            key = screen.getkey()
        except curses.error:
            continue
        if key in ("q", "Q", "\x1b"):
            if not game or small:
                return
            game = None
        elif small:
            continue
        elif game:
            if game.hull:
                game.key(key)
            elif key == "r":
                game = Orbit()
        elif key in ("j", "k", "KEY_UP", "KEY_DOWN"):
            selected = 1 - selected
        elif key in ("1", "2", "\n", "\r", "KEY_ENTER"):
            if key in ("1", "2"):
                selected = int(key) - 1
            if selected == 0:
                game = Orbit()
            else:
                # Load only this sibling script, even under Python's isolated mode.
                runpy.run_path(str(Path(__file__).with_name("snake.py")))["main"](screen)
                palette()
                screen.clear()


if __name__ == "__main__":
    curses.wrapper(main)
