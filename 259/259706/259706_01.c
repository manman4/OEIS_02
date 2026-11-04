/*
 * 259706_01.c  --  A259706(n) = Sum_k k*A259707(n,k) を n = 1..N について出力する。a(1) = 0。
 *
 * 出力: 「0, 0, 0, 2, 16, 160, 1440, 15120, ...」のように 1 行にカンマ区切りで書く。
 *
 * 公式: a(n) = (n-1)! * floor((n-2)^2/4) / 3.
 * 証明の要点:
 *   1 から始まる順列 (1, p2, ..., pn) の弧は n-1 本（番号 0..n-2）で、弧 i と弧 j が同じ側
 *   なのは j-i が偶数のとき。重なりになりうるのは j-i >= 2 のペア（隣どうしは端点を共有）。
 *   (1) そのペアの個数: 偶数番と奇数番の弧の本数は ceil((n-1)/2), floor((n-1)/2) なので
 *       C(ceil((n-1)/2),2) + C(floor((n-1)/2),2) = floor((n-2)^2/4)。
 *   (2) 各ペアが交差する順列の割合は 1/3:
 *       - 先頭（値 1）を含まないとき、4 つの端点の値は {2..n} の一様な 4 元集合を一様な順に
 *         並べたもの。4 点を 2 本の弧に分ける 3 通りのうち交差は 1 通りで、どれも同じ確率。
 *       - 弧 0 = (1, a) を含むとき、もう一方を (b, c) とすると、交差は a が b と c の間にある
 *         ときだけ。a, b, c は {2..n} の相異なる値を一様な順に並べたものなので確率 1/3。
 *   (3) 期待値の線形性から、重なりの総数 = (n-1)! * floor((n-2)^2/4) / 3。
 *   n = 1 では弧がないので a(1) = 0 で、公式も 0!*floor(1/4)/3 = 0 を与える。
 *   n >= 4 では 3 | (n-1)!、n <= 3 では floor((n-2)^2/4) = 0 なので、割り算は常に割り切れる。
 *
 * 検算: n <= 10 では順列を全部たどって重なりを数え、公式の値と照合する（不一致なら停止）。
 *
 * コンパイル: gcc -O2 -std=c17 -Wall -Wextra -Wpedantic -Werror -o 259706_01 259706_01.c
 * 実行:       ./259706_01 N
 */
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef MAXN
#define MAXN 5000
#endif
#define CHECK_MAXN 10 /* 総当たりで検算する上限 */
#define BASE 1000000000u

/* ---------- 多倍長整数（10^9 進、下位桁から） ---------- */

typedef struct {
    uint32_t *d;
    size_t len, cap;
} big;

static void die(const char *msg)
{
    fprintf(stderr, "error: %s\n", msg);
    exit(EXIT_FAILURE);
}

static void big_reserve(big *x, size_t need)
{
    if (need <= x->cap) return;
    size_t nc = x->cap ? x->cap : 16;
    while (nc < need) {
        if (nc > SIZE_MAX / 2 / sizeof *x->d) die("number too large");
        nc *= 2;
    }
    uint32_t *p = realloc(x->d, nc * sizeof *p);
    if (!p) die("out of memory");
    x->d = p;
    x->cap = nc;
}

static void big_set(big *x, uint32_t v) /* v < BASE */
{
    big_reserve(x, 1);
    x->d[0] = v;
    x->len = 1;
}

static void big_copy(big *dst, const big *src)
{
    big_reserve(dst, src->len);
    memcpy(dst->d, src->d, src->len * sizeof *src->d);
    dst->len = src->len;
}

/* x *= m （m < 2^32。各桁 < 10^9 なので積 + 繰り上がり < 10^9 * 2^32 + 2^32 < 2^64） */
static void big_mul_small(big *x, uint32_t m)
{
    if (m == 0) {
        big_set(x, 0);
        return;
    }
    uint64_t carry = 0;
    for (size_t i = 0; i < x->len; i++) {
        uint64_t t = (uint64_t)x->d[i] * m + carry;
        x->d[i] = (uint32_t)(t % BASE);
        carry = t / BASE;
    }
    while (carry) {
        big_reserve(x, x->len + 1);
        x->d[x->len++] = (uint32_t)(carry % BASE);
        carry /= BASE;
    }
}

/* x /= m、余りを返す（余り < m なので rem * BASE + 桁 < 2^32 * 10^9 + 10^9 < 2^64） */
static uint32_t big_div_small(big *x, uint32_t m)
{
    uint64_t rem = 0;
    for (size_t i = x->len; i-- > 0;) {
        uint64_t t = rem * BASE + x->d[i];
        x->d[i] = (uint32_t)(t / m);
        rem = t % m;
    }
    while (x->len > 1 && x->d[x->len - 1] == 0) x->len--;
    return (uint32_t)rem;
}

static void big_print(const big *x)
{
    if (printf("%u", x->d[x->len - 1]) < 0) die("printf failed");
    for (size_t i = x->len - 1; i-- > 0;)
        if (printf("%09u", x->d[i]) < 0) die("printf failed");
}

/* 値が 2^64 未満なら out に入れて 1 を返す */
static int big_to_u64(const big *x, uint64_t *out)
{
    uint64_t v = 0;
    for (size_t i = x->len; i-- > 0;) {
        if (v > (UINT64_MAX - x->d[i]) / BASE) return 0;
        v = v * BASE + x->d[i];
    }
    *out = v;
    return 1;
}

/* ---------- 総当たりによる検算 ---------- */

static int bn;
static int used[CHECK_MAXN + 2];
static int arc_lo[CHECK_MAXN + 1], arc_hi[CHECK_MAXN + 1];
static uint64_t total;

static void dfs(int len, int last, uint64_t ov)
{
    if (len == bn) {
        total += ov;
        return;
    }
    const int e = len - 1;
    for (int v = 2; v <= bn; v++) {
        if (used[v]) continue;
        const int a = last < v ? last : v;
        const int b = last < v ? v : last;
        uint64_t add = 0;
        for (int j = e - 2; j >= 0; j -= 2) {
            const int p = arc_lo[j], q = arc_hi[j];
            add += (p < a && a < q && q < b) || (a < p && p < b && b < q);
        }
        arc_lo[e] = a;
        arc_hi[e] = b;
        used[v] = 1;
        dfs(len + 1, v, ov + add);
        used[v] = 0;
    }
}

static uint64_t brute(int n)
{
    memset(used, 0, sizeof used);
    bn = n;
    total = 0;
    used[1] = 1;
    dfs(1, 1, 0);
    return total;
}

/* ---------- main ---------- */

static void usage(FILE *fp)
{
    fprintf(fp,
            "usage: ./259706_01 N\n"
            "  A259706(n) (n = 1..N, a(1) = 0) を 1 行にカンマ区切りで出力する。1 <= N <= %d。\n"
            "  n <= %d は順列の総当たりでも計算して照合する。\n",
            MAXN, CHECK_MAXN);
}

static int parse_n(const char *s)
{
    if (!*s) return -1;
    for (const char *p = s; *p; p++)
        if (*p < '0' || *p > '9') return -1;
    errno = 0;
    char *end;
    long v = strtol(s, &end, 10);
    if (errno != 0 || *end != '\0' || v < 1 || v > MAXN) return -1;
    return (int)v;
}

int main(int argc, char **argv)
{
    if (argc == 2 && (strcmp(argv[1], "--help") == 0 || strcmp(argv[1], "-h") == 0)) {
        usage(stdout);
        return EXIT_SUCCESS;
    }
    if (argc != 2) {
        usage(stderr);
        return EXIT_FAILURE;
    }
    int N = parse_n(argv[1]);
    if (N < 0) {
        fprintf(stderr, "error: N must be an integer in 1..%d\n", MAXN);
        return EXIT_FAILURE;
    }

    big fact = {0}, term = {0};
    big_set(&fact, 1); /* (n-1)! */
    for (int n = 1; n <= N; n++) {
        if (n >= 2) big_mul_small(&fact, (uint32_t)(n - 1));
        /* q = floor((n-2)^2/4) <= MAXN^2/4 < 2^32 */
        uint64_t m = (uint64_t)(n >= 2 ? n - 2 : 2 - n);
        uint32_t q = (uint32_t)(m * m / 4);
        big_copy(&term, &fact);
        big_mul_small(&term, q);
        if (big_div_small(&term, 3) != 0) die("not divisible by 3 (bug)");

        if (n <= CHECK_MAXN) {
            uint64_t v;
            if (!big_to_u64(&term, &v) || v != brute(n)) {
                fprintf(stderr, "error: formula and brute force differ at n=%d\n", n);
                return EXIT_FAILURE;
            }
        }
        if (n > 1 && fputs(", ", stdout) == EOF) die("write failed");
        big_print(&term);
    }
    if (putchar('\n') == EOF || fflush(stdout) == EOF) die("write failed");
    free(fact.d);
    free(term.d);
    return EXIT_SUCCESS;
}
