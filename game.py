import random
import sys

def guess_number():
    print("=" * 50)
    print("  *** 欢迎来到猜数字游戏！ ***")
    print("=" * 50)

    while True:
        print("\n请选择难度：")
        print("  1. 简单 (1-50, 10次机会)")
        print("  2. 中等 (1-100, 7次机会)")
        print("  3. 困难 (1-200, 5次机会)")
        print("  0. 退出游戏")

        choice = input("\n请输入选项 (0-3): ").strip()

        if choice == "0":
            print("\n再见！下次再来玩~")
            sys.exit(0)
        elif choice == "1":
            play_round("简单", 50, 10)
        elif choice == "2":
            play_round("中等", 100, 7)
        elif choice == "3":
            play_round("困难", 200, 5)
        else:
            print("无效选项，请重新输入！")

def play_round(difficulty, max_num, max_guesses):
    target = random.randint(1, max_num)
    guesses_left = max_guesses
    history = []

    print(f"\n--- {difficulty}模式 ---")
    print(f"我已经想好了一个 1-{max_num} 之间的数字，你只有 {max_guesses} 次机会！")

    while guesses_left > 0:
        print(f"\n剩余次数: {guesses_left}")
        guess_str = input(f"请输入你猜的数字 (1-{max_num}): ").strip()

        if not guess_str.isdigit():
            print("请输入有效的整数！")
            continue

        guess = int(guess_str)
        if guess < 1 or guess > max_num:
            print(f"数字必须在 1-{max_num} 之间！")
            continue

        history.append(guess)
        guesses_left -= 1

        if guess == target:
            print(f"\n*** 恭喜你猜对了！答案就是 {target}！ ***")
            print(f"你用了 {max_guesses - guesses_left} 次猜中。")
            print(f"你的猜测记录: {history}")
            return

        if guesses_left == 0:
            break

        if guess < target:
            print(f"太小了！往上猜！")
        else:
            print(f"太大了！往下猜！")

        if guesses_left <= 2:
            print(f"⚠️ 快用完了！")

    print(f"\n😢 很遗憾，机会用完了！答案是 {target}。")
    print(f"你的猜测记录: {history}")

if __name__ == "__main__":
    try:
        guess_number()
    except KeyboardInterrupt:
        print("\n\n再见！")
        sys.exit(0)
