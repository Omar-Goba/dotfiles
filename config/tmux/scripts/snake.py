"""Phosphor Snake. Two terminal columns per square, no files or dependencies."""

import curses
import random
import time
from collections import deque

UP, DOWN, LEFT, RIGHT = (0, -1), (0, 1), (-1, 0), (1, 0)
MOVES = {
    key: direction
    for direction, keys in (
        (UP, ("k", "w", "KEY_UP")), (DOWN, ("j", "s", "KEY_DOWN")),
        (LEFT, ("h", "a", "KEY_LEFT")), (RIGHT, ("l", "d", "KEY_RIGHT")),
    )
    for key in keys
}


class Game:
    def __init__(self, width, height):
        self.width, self.height = width, height
        self.body = deque((width // 2 - i, height // 2) for i in range(5))
        self.direction = RIGHT
        self.turns = deque()
        self.state = "READY"
        self.food = self.spawn()

    @property
    def score(self):
        return len(self.body) - 5

    @property
    def delay(self):
        return max(0.065, 0.17 - self.score * 0.005)

    def spawn(self):
        occupied = set(self.body)
        free = [(x, y) for y in range(self.height) for x in range(self.width)
                if (x, y) not in occupied]
        return random.choice(free) if free else None

    def turn(self, direction):
        if self.state not in ("READY", "PLAY") or len(self.turns) >= 2:
            return
        dx, dy = self.turns[-1] if self.turns else self.direction
        if direction == (-dx, -dy):
            return
        self.state = "PLAY"
        if direction != (dx, dy):
            self.turns.append(direction)

    def step(self):
        if self.turns:
            self.direction = self.turns.popleft()
        dx, dy = self.direction
        x, y = self.body[0]
        head = x + dx, y + dy
        # The tail vacates its square on this move unless we eat.
        if not (0 <= head[0] < self.width and 0 <= head[1] < self.height) or (
            head in self.body and head != self.body[-1]
        ):
            self.state = "GAME OVER"
            return
        self.body.appendleft(head)
        if head == self.food:
            self.food = self.spawn()
            if self.food is None:
                self.state = "YOU WIN"
        else:
            self.body.pop()


def draw(screen, game, best, colors):
    green, mint, dim, amber, badge = colors
    rows, cols = screen.getmaxyx()
    width, height = game.width * 2, game.height
    left, top = (cols - width) // 2, (rows - height) // 2
    screen.erase()
    if left < 2 or top < 3:
        if game.state == "PLAY":
            game.state = "PAUSED"
        screen.addnstr(0, 0, "Enlarge terminal or Q to quit", max(0, cols - 1))
        return

    def center(row, text, color):
        screen.addstr(row, (cols - len(text)) // 2, text, color)

    screen.addstr(top - 3, left, "SNAKE", green | curses.A_BOLD)
    stats = f"{game.score:03}   BEST {best:03}"
    screen.addstr(top - 3, left + width - len(stats), stats, mint)
    for y in (top - 1, top + height):
        screen.addstr(y, left - 1, "+" + "-" * width + "+", dim)
    for y in range(top, top + height):
        for x in (left - 1, left + width):
            screen.addstr(y, x, "|", dim)
    if game.food:
        x, y = game.food
        screen.addstr(top + y, left + 2 * x, "<>", amber | curses.A_BOLD)
    for i, (x, y) in enumerate(game.body):
        color = mint if i == 0 else dim if i >= len(game.body) - 2 else green
        screen.addstr(top + y, left + 2 * x, "  ", color | curses.A_REVERSE)

    if game.state == "READY":
        center(top + 1, "HJKL / WASD / ARROWS", mint)
    elif game.state != "PLAY":
        center(top + height // 2, f"  {game.state}  ", badge)
    hints = {"READY": "Move to start", "PLAY": "Space pause", "PAUSED": "Space resume"}
    center(top + height + 2, hints.get(game.state, "R restart") + "   Q quit", dim)


def main(screen):
    curses.curs_set(0)
    if hasattr(curses, "set_escdelay"):
        curses.set_escdelay(35)
    colors = [0, curses.A_BOLD, curses.A_DIM, curses.A_BOLD, curses.A_REVERSE]
    if curses.has_colors():
        palette = (46, 156, 71, 221) if curses.COLORS >= 256 else (2, 7, 2, 3)
        for i, fg in enumerate(palette, 1):
            curses.init_pair(i, fg, curses.COLOR_BLACK)
            colors[i - 1] = curses.color_pair(i)
        colors[4] = colors[3] | curses.A_REVERSE

    rows, cols = screen.getmaxyx()
    game = Game(max(11, (cols - 4) // 2), max(6, rows - 6))
    best = 0
    deadline = time.monotonic()
    while True:
        best = max(best, game.score)
        draw(screen, game, best, colors)
        playing = game.state == "PLAY"
        screen.timeout(max(1, int((deadline - time.monotonic()) * 1000)) if playing else -1)
        try:
            key = screen.getkey()
        except curses.error:
            key = None
        if key in ("q", "Q", "\x1b"):
            return
        if key in ("r", "R") and game.state in ("GAME OVER", "YOU WIN"):
            game = Game(game.width, game.height)
        elif key == " " and game.state in ("PLAY", "PAUSED"):
            game.state = "PAUSED" if playing else "PLAY"
        elif key in MOVES:
            game.turn(MOVES[key])
        if game.state == "PLAY":
            if not playing:
                deadline = time.monotonic() + game.delay
            elif time.monotonic() >= deadline:
                game.step()
                deadline = time.monotonic() + game.delay


if __name__ == "__main__":
    curses.wrapper(main)
