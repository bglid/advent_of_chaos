import argparse
import numpy as np


# this'll get the number of steps needed
def quadratic_solver(str_len: int, steps: int) -> int:
    return int((np.sqrt(1 + 8 * (steps - str_len)) + 1) / 2)


def main(seed: str, start: int, length: int):
    str_len = len(seed)
    quad_res = quadratic_solver(str_len=str_len, steps=start)

    gen_buf = np.full(2 * quad_res, "")
    gen_buf[:str_len] = list(seed)
    cur_buf = np.full(quad_res, "")
    j = str_len
    print(quad_res)

    for i in range(1, quad_res + 1):
        cur_buf[:i] = gen_buf[i - 1 : 2 * i - 1][::-1]

        pointer = min(i, len(gen_buf) - j)
        gen_buf[j : j + pointer] = cur_buf[:pointer]
        j += pointer

    # next one for the password (I was off by one lol)
    offset = start - 1 - (str_len + (quad_res - 1) * quad_res // 2)
    print("".join(cur_buf[offset : offset + length]))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--file", type=str)
    args = parser.parse_args()

    with open(args.file, "r") as open_file:
        seed = open_file.readline().partition(":")[2].strip()
        start = int(open_file.readline().partition(":")[2])
        length = int(open_file.readline().partition(":")[2])

    main(seed, start, length)
