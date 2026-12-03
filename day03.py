import numpy as np

with open("inputs/day03.txt") as f:
    grid = np.array([list(line.strip()) for line in f])

n = grid.shape[0]
count = 0

for size in range(1, n):
    for r in range(n - size):
        for c in range(n - size):
            if (
                grid[r, c] == "#"
                and grid[r + size, c] == "#"
                and grid[r, c + size] == "#"
                and grid[r + size, c + size] == "#"
            ):
                count += 1

print(count)
