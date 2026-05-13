import time
import sys
import argparse

# ANSI escape codes
CLEAR = "\033[2J"
CURSOR_HOME = "\033[H"
HIDE_CURSOR = "\033[?25l"
SHOW_CURSOR = "\033[?25h"
RESET = "\033[0m"


def interpolate_color(t, r1, g1, b1, r2, g2, b2):
    """Linearly interpolate between two RGB colors at position t (0..1)."""
    r = int(r1 + (r2 - r1) * t)
    g = int(g1 + (g2 - g1) * t)
    b = int(b1 + (b2 - b1) * t)
    return r, g, b


def bg_color(r, g, b):
    return f"\033[48;2;{r};{g};{b}m"


def fg_color(r, g, b):
    return f"\033[38;2;{r};{g};{b}m"


def format_time(seconds):
    h = seconds // 3600
    m = (seconds % 3600) // 60
    s = seconds % 60
    if h > 0:
        return f"{h:02}:{m:02}:{s:02}"
    return f"{m:02}:{s:02}"


def countdown(total_seconds):
    try:
        print(HIDE_CURSOR, end="", flush=True)

        while total_seconds >= 0:
            ratio = 0 if total_seconds == 0 else total_seconds / (total_seconds + 1)  # approximate

            # Color scheme: green (#2ecc71) → yellow (#f1c40f) → red (#e74c3c)
            if ratio > 0.5:
                # Green → Yellow
                t = (1 - ratio) * 2
                r, g, b = interpolate_color(t, 46, 204, 113, 241, 196, 15)
            else:
                # Yellow → Red
                t = (0.5 - ratio) * 2
                r, g, b = interpolate_color(t, 241, 196, 15, 231, 76, 60)

            time_str = format_time(total_seconds)

            # Calculate centered position
            cols, rows = 80, 10

            # Build screen
            screen = CLEAR + CURSOR_HOME
            for row in range(rows):
                screen += bg_color(r, g, b) + " " * cols + "\n"

            # Overlay time text in center
            center_row = rows // 2
            center_col = (cols - len(time_str) - 2) // 2
            screen += f"\033[{center_row};{center_col}H"
            screen += bg_color(r, g, b) + fg_color(255, 255, 255)
            screen += f" {time_str} "
            screen += RESET + "\n"

            sys.stdout.write(screen)
            sys.stdout.flush()

            if total_seconds == 0:
                break

            time.sleep(1)
            total_seconds -= 1

    except KeyboardInterrupt:
        pass
    finally:
        print(SHOW_CURSOR + RESET, end="", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Terminal countdown clock with dynamic background color.")
    parser.add_argument("time", nargs="?", default="60", help="Countdown time in seconds (default: 60)")
    parser.add_argument("-m", "--minutes", type=int, default=0, help="Countdown time in minutes")
    parser.add_argument("-s", "--seconds", type=int, default=0, help="Countdown time in seconds (combined with -m)")
    args = parser.parse_args()

    if args.minutes or args.seconds:
        total = args.minutes * 60 + args.seconds
    else:
        total = int(args.time)

    if total <= 0:
        print("Error: time must be positive")
        sys.exit(1)

    print(f"Starting countdown: {format_time(total)}")
    countdown(total)
