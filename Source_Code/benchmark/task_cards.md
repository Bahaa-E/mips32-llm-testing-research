# Benchmark task cards

Expected words use unsigned decimal notation. Negative two’s-complement returns and their unsigned representations are bitwise identical. See fixtures.json for all random cases, returned values, and their fixed order. Every task has three ordinary cases, eight targeted cases, and 32 random suites of eight. The complete generation prompt is in prompts.json. Valid behavior may include a mathematical magnitude of 2³¹ or a difference of 2³²−1.

## A1

Saturating signed addition. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. First mathematical sum just outside each limit.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [18, 25, 37] |
| Edge | [[2147483647, 1], [-2147483648, -1], [2147483647, 0], [-2147483648, 0], [2147483647, -1], [-2147483648, 1], [2147483647, -2147483648], [0, 0]] | [2147483647, 2147483648, 2147483647, 2147483648, 2147483646, 2147483649, 4294967295, 0] |


## A2

Floor of mathematical (x+y)/2. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. Odd sums, opposite signs, overflow of intermediary.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [9, 12, 18] |
| Edge | [[2147483647, 2147483647], [-2147483648, -2147483648], [-2147483648, 2147483647], [-1, 0], [1, 0], [-3, -2], [2147483647, 2147483646], [-2147483648, -2147483647]] | [2147483647, 2147483648, 4294967295, 4294967295, 0, 4294967293, 2147483646, 2147483648] |


## A3

Compare the unsigned words x and y; return −1, 0 or 1. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. Sign-bit transition.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [1, 1, 1] |
| Edge | [[0, -1], [-1, 0], [-2147483648, 2147483647], [2147483647, -2147483648], [0, 0], [-1, -1], [-2147483648, -2147483648], [-2, -1]] | [4294967295, 1, 1, 4294967295, 0, 0, 0, 4294967295] |


## A4

Unsigned absolute difference of signed x,y. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. Distance from INT_MIN to INT_MAX.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [8, 17, 23] |
| Edge | [[-2147483648, 2147483647], [2147483647, -2147483648], [0, 0], [-2147483648, 0], [2147483647, 0], [-1, -1], [-1, 0], [2147483647, 2147483646]] | [4294967295, 4294967295, 0, 2147483648, 2147483647, 0, 1, 1] |


## A5

Rotate x left by k, 0≤k≤31. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words. k is 0 to 31. 

Selection rationale. Zero rotation and word ends.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [416, 336, 3840] |
| Edge | [[1, 0], [1, 31], [-2147483648, 1], [-1, 31], [0, 0], [0, 31], [2147483647, 1], [-2, 31]] | [1, 2147483648, 1, 4294967295, 0, 0, 4294967294, 2147483647] |


## A6

Sign-extend low 12 bits of x. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Bit 11 and unrelated high bits.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [13, 25, 37] |
| Edge | [[0], [2047], [2048], [4095], [4096], [-1], [-2147483648], [2147483647]] | [0, 2047, 4294965248, 4294967295, 0, 4294967295, 0, 4294967295] |


## L1

Population count of the 32-bit word. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Zero and all ones.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [3, 3, 3] |
| Edge | [[0], [-1], [1], [-2147483648], [2147483647], [1431655765], [-1431655766], [65536]] | [0, 32, 1, 1, 31, 16, 16, 1] |


## L2

Trailing zero-bit count; return 32 for zero. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Single top bit.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [0, 0, 0] |
| Edge | [[0], [1], [2], [-2147483648], [-1], [65536], [2147483647], [1073741824]] | [32, 0, 1, 31, 0, 16, 0, 30] |


## L3

Decimal digit count of abs(x); zero has one digit. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Powers of ten and INT_MIN.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [2, 2, 2] |
| Edge | [[0], [9], [10], [99], [100], [-10], [-2147483648], [2147483647]] | [1, 1, 2, 2, 3, 2, 10, 10] |


## L4

gcd(abs(x),abs(y)); gcd(0,0)=0, return unsigned. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. Zero arguments and unsigned magnitude.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [1, 1, 1] |
| Edge | [[0, 0], [-2147483648, 0], [0, -2147483648], [-7, 7], [2147483647, 1], [1, 2147483647], [-2147483648, -2], [8, 4]] | [0, 2147483648, 2147483648, 7, 1, 1, 2, 4] |


## L5

Smallest k for 2^k≥x, 1≤x≤INT_MAX. Scalar arguments in order in $a0. Arguments are 32-bit words. x is 1 through 2147483647. 

Selection rationale. Exact power and its neighbors.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [4, 5, 6] |
| Edge | [[1], [2], [3], [4], [7], [8], [9], [2147483647]] | [0, 1, 2, 2, 3, 3, 4, 31] |


## L6

Alternating digit sum of abs(x), starting positive at the units digit. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Internal zero and sign.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [2, 3, 4] |
| Edge | [[0], [1], [-1], [10], [101], [1000], [-2147483648], [2147483647]] | [0, 1, 1, 4294967295, 2, 4294967295, 13, 12] |


## V1

Array sum modulo 2^32. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Empty and wrap-around.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [8, 17, 23] |
| Edge | [[[]], [[0]], [[2147483647, 1]], [[-2147483648, -1]], [[2147483647, -2147483648]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]], [[2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647]], [[-1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1]]] | [0, 0, 2147483648, 2147483647, 4294967295, 0, 4294967280, 0] |


## V2

1 if signed nondecreasing, else 0. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Empty, equal pair, late inversion.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [0, 1, 0] |
| Edge | [[[]], [[0]], [[1, 1]], [[1, 0]], [[-2147483648, 2147483647]], [[2147483647, -2147483648]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1]], [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]]] | [1, 1, 1, 0, 1, 0, 0, 1] |


## V3

Count strict rises of adjacent elements. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Empty, singleton and plateau.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [1, 1, 1] |
| Edge | [[[]], [[0]], [[1, 1]], [[1, 0]], [[0, 1]], [[-2147483648, 2147483647]], [[2147483647, -2147483648]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]]] | [0, 0, 0, 0, 1, 1, 0, 1] |


## V4

Longest run of adjacent equal values, empty gives 0. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Last run and ties.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [1, 2, 1] |
| Edge | [[[]], [[0]], [[1, 1]], [[1, 2]], [[1, 1, 2, 2]], [[1, 2, 2]], [[7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7]], [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]]] | [0, 1, 2, 1, 2, 2, 16, 1] |


## V5

Number of distinct values. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Nonadjacent duplicates.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [4, 2, 5] |
| Edge | [[[]], [[0]], [[1, 1]], [[1, 2]], [[1, 2, 1]], [[-2147483648, 2147483647, -2147483648]], [[4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4]], [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]]] | [0, 1, 1, 2, 2, 2, 1, 16] |


## V6

Maximum sum over contiguous subarrays, empty allowed; values in [−1000,1000]. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -1000 to 1000 inclusive. 

Selection rationale. All negative and optimal suffix.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [9, 17, 23] |
| Edge | [[[]], [[0]], [[-1]], [[1000]], [[-1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000, -1000]], [[1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000]], [[-2, 3, -1, 4]], [[4, -8, 2, 6]]] | [0, 0, 0, 1000, 0, 16000, 6, 8] |


## P1

Clamp x to inclusive [lo,hi], lo≤hi. Scalar arguments in order in $a0, $a1, $a2. Arguments are 32-bit words. lo <= hi in signed order. 

Selection rationale. Endpoints and degenerate interval.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[4, 2, 11], [9, 3, 6], [5, 1, 9]] | [4, 6, 5] |
| Edge | [[0, 0, 0], [1, 0, 0], [-1, 0, 0], [-2147483648, -2147483648, 2147483647], [2147483647, -2147483648, 2147483647], [0, -2147483648, 2147483647], [-2147483648, 2147483647, 2147483647], [2147483647, -2147483648, -2147483648]] | [0, 0, 0, 2147483648, 2147483647, 0, 2147483647, 2147483648] |


## P2

Signed median of three words. Scalar arguments in order in $a0, $a1, $a2. Arguments are 32-bit words.  

Selection rationale. Equal values and extreme operands.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[4, 2, 11], [9, 3, 6], [5, 1, 9]] | [4, 6, 5] |
| Edge | [[0, 0, 0], [-2147483648, 2147483647, -2147483648], [2147483647, -2147483648, 2147483647], [-2147483648, 0, 2147483647], [2147483647, 0, -2147483648], [-1, -1, 1], [1, -1, -1], [0, 1, 0]] | [0, 2147483648, 2147483647, 0, 0, 4294967295, 4294967295, 0] |


## P3

Sum of magnitudes modulo 2^32; call supplied magnitude per item. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. Call magnitude with item in $a0 exactly once per item; unsigned magnitude in $v0.

Selection rationale. INT_MIN and live caller-saved data.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [14, 17, 23] |
| Edge | [[[]], [[0]], [[-2147483648]], [[2147483647]], [[-2147483648, -2147483648]], [[-1, 1]], [[7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7]], [[-2147483648, 2147483647, 1]]] | [0, 0, 2147483648, 2147483647, 0, 2, 112, 0] |


## P4

Sum positive items modulo 2^32; call supplied positive per item. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. Call positive with item in $a0 exactly once per item; $v0 returns max(0,item).

Selection rationale. Final positive and zero.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [11, 17, 23] |
| Edge | [[[]], [[0]], [[-1]], [[2147483647]], [[2147483647, 1]], [[-2147483648, 2147483647]], [[-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1]], [[2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647, 2147483647]]] | [0, 0, 0, 2147483647, 2147483648, 2147483647, 1, 4294967280] |


## P5

Lexicographic signed comparison of equal-length arrays, returning −1,0,1. Equal-length read-only word-array base pointers in $a0 and $a1; common length in $a2. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Empty, equal prefix, final difference.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, 3], [2, 4]], [[3, 4, 2], [1, 4, 2]], [[4, 7, 6], [4, 7, 6]]] | [4294967295, 1, 0] |
| Edge | [[[], []], [[0], [0]], [[0], [1]], [[-2147483648], [2147483647]], [[2147483647], [-2147483648]], [[1, 1], [1, 0]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]]] | [0, 0, 4294967295, 4294967295, 1, 1, 0, 1] |


## P6

Sum (i+1)*a[i] modulo 2^32, zero-based i; call supplied lowmul per item. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. Call lowmul once per item with the item in $a0 and one-based index in $a1; product low word in $v0.

Selection rationale. Position, sign and wrap-around.

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [27, 36, 56] |
| Edge | [[[]], [[0]], [[-2147483648]], [[2147483647]], [[2147483647, 2147483647]], [[0, 2147483647]], [[1, 0]], [[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]]] | [0, 0, 2147483648, 2147483647, 2147483645, 4294967294, 1, 136] |


## R1

Reverse all 32 bits of x.. Scalar arguments in order in $a0. Arguments are 32-bit words.  

Selection rationale. Zero, all bits set, and each end of the word..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13], [25], [37]] | [2952790016, 2550136832, 2751463424] |
| Edge | [[0], [1], [-2147483648], [2147483647], [-1], [1431655765], [-1431655766], [65536]] | [0, 2147483648, 1, 4294967294, 4294967295, 2863311530, 1431655765, 32768] |


## R2

Return the carry out of the sum of unsigned 32-bit x and y as 0 or 1.. Scalar arguments in order in $a0, $a1. Arguments are 32-bit words.  

Selection rationale. Exact carry threshold and sign-bit transitions..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[13, 5], [21, 4], [30, 7]] | [0, 0, 0] |
| Edge | [[-1, 1], [-1, 0], [0, -1], [-2147483648, -2147483648], [2147483647, 2147483647], [2147483647, 1], [0, 0], [-1, -1]] | [1, 0, 0, 1, 0, 0, 0, 1] |


## R3

Return the longest contiguous strictly increasing run. Empty gives zero.. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Equality breaks a run; check late maximum and singletons..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [2, 2, 2] |
| Edge | [[[]], [[0]], [[1, 1]], [[1, 0]], [[1, 2]], [[2, 1, 2, 3]], [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]], [[3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3]]] | [0, 1, 1, 1, 2, 3, 16, 1] |


## R4

Count adjacent pairs with strictly opposite signs. A zero participates in no pair.. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Zero separators, extremes and alternating signs..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [2, 0, 0] |
| Edge | [[[]], [[0]], [[-1, 1]], [[1, -1]], [[-1, 0, 1]], [[-2147483648, 2147483647]], [[1, 1]], [[-1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1]]] | [0, 0, 1, 1, 0, 1, 0, 15] |


## R5

Count indices at which the two equal-length arrays have equal words.. Equal-length read-only word-array base pointers in $a0 and $a1; common length in $a2. Array length 0 to 16 inclusive; signed elements from -2147483648 to 2147483647. 

Selection rationale. Empty, first or last mismatch, full equality..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, 3], [2, 4]], [[3, 4, 2], [1, 4, 2]], [[4, 7, 6], [4, 7, 6]]] | [1, 2, 3] |
| Edge | [[[], []], [[0], [0]], [[0], [1]], [[-2147483648], [2147483647]], [[2147483647], [-2147483648]], [[1, 1], [1, 0]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]], [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]]] | [0, 1, 0, 0, 0, 1, 16, 15] |


## R6

Return the largest a[i]-a[j] over i<j, or zero if all differences are negative or there is no pair.. Read-only word-array base in $a0, length in $a1. Array length 0 to 16 inclusive; signed elements from -1000 to 1000 inclusive. 

Selection rationale. Earliest peak, late trough, all increasing, and largest possible drop..

| Suite | Arguments in order | Expected unsigned return words in the same order |
|---|---|---|
| Ordinary | [[[2, -3, 5, 4]], [[5, 5, 7]], [[9, 2, 6, 5, 1]]] | [5, 0, 8] |
| Edge | [[[]], [[0]], [[1, 2]], [[2, 1]], [[1, 1]], [[1000, -1000]], [[-1000, 1000]], [[2, 9, 0, -4]]] | [0, 0, 0, 1, 0, 2000, 0, 13] |
