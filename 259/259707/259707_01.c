/*
 * 259707_01.c  --  A259707 の三角形を n = 1..N 行まで計算し、b259707_01.txt に保存する。
 *
 * A259707: T(n,k) = number of permutations of n elements which have k overlaps.
 *
 * 定義（OEIS 掲載データ n = 2..7 の全 19 項と一致を確認済み）:
 *   1 から始まる順列 (1, p2, ..., pn) を考え、隣り合う値 p_i, p_{i+1} を弧で結ぶ。
 *   弧は 1 本目を上、2 本目を下、3 本目を上 … と交互に描き、
 *   同じ側にある 2 本の弧が交差していればそれを「重なり」1 つと数える。
 *   T(1,0) = 1（弧がないので重なり 0）。OEIS は n = 2 から始まる。
 *
 * 出力: 各行を順につないだ列を「i T」の形で 1 行 1 項ずつ書く。i は 1 から振る。
 *   n = 1 の行は 1 項だけなので、i >= 2 の番号は OEIS（OFFSET 2）の番号と一致する。
 *
 * 計算方法: (n-1)! 個の順列を深さ優先で全部たどる（枝刈りなし）。
 *   新しい弧 e を置くとき、同じ側の弧は e-2, e-4, ... だけなので、それらとの交差だけを足す。
 *   （隣り合う弧 e-1 は反対側。さらに隣の弧は端点を共有するので交差しない。）
 *
 * 安全性:
 *   - 行和が (n-1)! になることを毎行確認する。
 *   - 保存ファイルは n = 1 から計算し直した値と照合してから使う（再開しても時間は節約されない）。
 *   - 新しい行ができるたびに、一時ファイルに全体を書いて fsync してから rename で置き換える。
 *   - N を小さく指定しても、保存済みの後ろの行は消さない。
 *
 * コンパイル: gcc -O2 -std=c17 -Wall -Wextra -Wpedantic -Werror -o 259707_01 259707_01.c
 * 実行:       ./259707_01 N
 */
#define _DEFAULT_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

#ifndef MAXN
#define MAXN 20 /* (MAXN-1)! < 2^64 であること。20 なら 19! ≈ 1.2e17 */
#endif
#if MAXN < 1 || MAXN > 21
#error "MAXN must be in 1..21 so that (MAXN-1)! fits in uint64_t"
#endif

/* 重なりの数の上限: 弧は n-1 本なので、ペアの数 C(n-1,2) < n^2/2 を超えない。 */
#define MAXK ((MAXN) * (MAXN) / 2 + 1)

#define OUT_PATH  "b259707_01.txt"
#define LOCK_PATH "b259707_01.txt.lock"
#define MAX_FILE_BYTES (64L * 1024 * 1024)

static int n_cur;
static int used[MAXN + 2];
static int arc_lo[MAXN + 1], arc_hi[MAXN + 1];
static uint64_t cnt[MAXK + 1];

static uint64_t *saved = NULL; /* 保存ファイルの値（通し番号 1 から） */
static size_t nsaved = 0, capsaved = 0;

static void die(const char *msg)
{
    fprintf(stderr, "error: %s\n", msg);
    exit(EXIT_FAILURE);
}

static void die_errno(const char *msg)
{
    fprintf(stderr, "error: %s: %s\n", msg, strerror(errno));
    exit(EXIT_FAILURE);
}

static void push_saved(uint64_t v)
{
    if (nsaved == capsaved) {
        size_t nc = capsaved ? capsaved * 2 : 1024;
        if (nc < capsaved || nc > SIZE_MAX / sizeof *saved) die("too many terms");
        uint64_t *p = realloc(saved, nc * sizeof *saved);
        if (!p) die("out of memory");
        saved = p;
        capsaved = nc;
    }
    saved[nsaved++] = v;
}

/* ---------- 計算 ---------- */

static void dfs(int len, int last, int ov)
{
    if (len == n_cur) {
        cnt[ov]++;
        return;
    }
    const int e = len - 1; /* 新しい弧の番号（0 始まり） */
    for (int v = 2; v <= n_cur; v++) {
        if (used[v]) continue;
        const int a = last < v ? last : v;
        const int b = last < v ? v : last;
        int add = 0;
        for (int j = e - 2; j >= 0; j -= 2) { /* 同じ側の弧だけ */
            const int p = arc_lo[j], q = arc_hi[j];
            add += (p < a && a < q && q < b) || (a < p && p < b && b < q);
        }
        if (ov + add >= MAXK) die("overlap count exceeds MAXK (bug)");
        arc_lo[e] = a;
        arc_hi[e] = b;
        used[v] = 1;
        dfs(len + 1, v, ov + add);
        used[v] = 0;
    }
}

/* 行 n を計算し、行の長さ（最大の k + 1）を返す。 */
static int compute_row(int n)
{
    memset(cnt, 0, sizeof cnt);
    memset(used, 0, sizeof used);
    n_cur = n;
    used[1] = 1;
    if (n == 1) {
        cnt[0] = 1;
    } else {
        /* 2 番目の値ごとに分けて進み具合を表示する */
        for (int v = 2; v <= n; v++) {
            arc_lo[0] = 1;
            arc_hi[0] = v;
            used[v] = 1;
            dfs(2, v, 0);
            used[v] = 0;
            if (n >= 12) {
                fprintf(stderr, "  row %d: branch %d/%d done\n", n, v - 1, n - 1);
            }
        }
    }
    int len = MAXK;
    while (len > 0 && cnt[len - 1] == 0) len--;
    if (len == 0) die("empty row (bug)");

    uint64_t sum = 0, fact = 1;
    for (int i = 0; i < len; i++) sum += cnt[i]; /* 総和 = (n-1)! < 2^64 */
    for (int i = 2; i <= n - 1; i++) fact *= (uint64_t)i;
    if (sum != fact) die("row sum is not (n-1)! (bug)");
    return len;
}

/* ---------- ファイル ---------- */

static void acquire_lock(void)
{
    int fd = open(LOCK_PATH, O_RDWR | O_CREAT | O_NOFOLLOW | O_CLOEXEC, 0644);
    if (fd < 0) die_errno("cannot open lock file " LOCK_PATH);
    struct stat st;
    if (fstat(fd, &st) != 0) die_errno("fstat lock file");
    if (!S_ISREG(st.st_mode) || st.st_nlink != 1) die("lock file is not a plain regular file");
    if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
        if (errno == EWOULDBLOCK) die("another instance is running (lock held)");
        die_errno("flock");
    }
    /* fd は終了まで開いたままにしてロックを保持する */
}

/* 保存ファイルを読み、形式を検査する。不正ならファイルを変えずに停止する。 */
static void load_saved(void)
{
    int fd = open(OUT_PATH, O_RDONLY | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) {
        if (errno == ENOENT) return;
        die_errno("cannot open " OUT_PATH);
    }
    struct stat st;
    if (fstat(fd, &st) != 0) die_errno("fstat " OUT_PATH);
    if (!S_ISREG(st.st_mode) || st.st_nlink != 1) die(OUT_PATH " is not a plain regular file");
    if (st.st_size > MAX_FILE_BYTES) die(OUT_PATH " is too large");

    size_t size = (size_t)st.st_size;
    char *buf = malloc(size + 1);
    if (!buf) die("out of memory");
    size_t got = 0;
    while (got < size) {
        ssize_t r = read(fd, buf + got, size - got);
        if (r < 0) {
            if (errno == EINTR) continue;
            die_errno("read " OUT_PATH);
        }
        if (r == 0) break;
        got += (size_t)r;
    }
    close(fd);
    buf[got] = '\0';

    size_t pos = 0;
    uint64_t expect = 1;
    unsigned long lineno = 0;
    while (pos < got) {
        char *nl = memchr(buf + pos, '\n', got - pos);
        if (!nl) {
            fprintf(stderr, "warning: ignoring incomplete last line of %s\n", OUT_PATH);
            break;
        }
        lineno++;
        const char *s = buf + pos;
        const char *end = nl;
        uint64_t vals[2];
        for (int f = 0; f < 2; f++) {
            if (s >= end || *s < '0' || *s > '9') {
                fprintf(stderr, "error: %s line %lu: bad format\n", OUT_PATH, lineno);
                exit(EXIT_FAILURE);
            }
            uint64_t x = 0;
            while (s < end && *s >= '0' && *s <= '9') {
                unsigned d = (unsigned)(*s - '0');
                if (x > (UINT64_MAX - d) / 10) {
                    fprintf(stderr, "error: %s line %lu: number too large\n", OUT_PATH, lineno);
                    exit(EXIT_FAILURE);
                }
                x = x * 10 + d;
                s++;
            }
            vals[f] = x;
            if (f == 0) {
                if (s >= end || *s != ' ') {
                    fprintf(stderr, "error: %s line %lu: bad format\n", OUT_PATH, lineno);
                    exit(EXIT_FAILURE);
                }
                s++;
            }
        }
        if (s != end) {
            fprintf(stderr, "error: %s line %lu: trailing characters\n", OUT_PATH, lineno);
            exit(EXIT_FAILURE);
        }
        if (vals[0] != expect) {
            fprintf(stderr, "error: %s line %lu: index %" PRIu64 ", expected %" PRIu64 "\n",
                    OUT_PATH, lineno, vals[0], expect);
            exit(EXIT_FAILURE);
        }
        push_saved(vals[1]);
        expect++;
        pos = (size_t)(nl - buf) + 1;
    }
    free(buf);
}

/* 全体を一時ファイルに書き、fsync してから rename で置き換える。 */
static void write_all(void)
{
    char tmp[] = OUT_PATH ".tmpXXXXXX";
    int fd = mkstemp(tmp);
    if (fd < 0) die_errno("mkstemp");
    if (fchmod(fd, 0644) != 0) {
        unlink(tmp);
        die_errno("fchmod");
    }
    FILE *fp = fdopen(fd, "w");
    if (!fp) {
        close(fd);
        unlink(tmp);
        die_errno("fdopen");
    }
    for (size_t i = 0; i < nsaved; i++) {
        if (fprintf(fp, "%zu %" PRIu64 "\n", i + 1, saved[i]) < 0) {
            fclose(fp);
            unlink(tmp);
            die_errno("write temp file");
        }
    }
    if (fflush(fp) != 0 || fsync(fileno(fp)) != 0) {
        fclose(fp);
        unlink(tmp);
        die_errno("flush/fsync temp file");
    }
    if (fclose(fp) != 0) {
        unlink(tmp);
        die_errno("close temp file");
    }

    struct stat st;
    if (lstat(OUT_PATH, &st) == 0) {
        if (!S_ISREG(st.st_mode) || st.st_nlink != 1) {
            unlink(tmp);
            die(OUT_PATH " is not a plain regular file; refusing to replace");
        }
    } else if (errno != ENOENT) {
        unlink(tmp);
        die_errno("lstat " OUT_PATH);
    }
    if (rename(tmp, OUT_PATH) != 0) {
        unlink(tmp);
        die_errno("rename");
    }
    int dfd = open(".", O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (dfd >= 0) {
        (void)fsync(dfd);
        close(dfd);
    }
}

/* ---------- main ---------- */

static void usage(FILE *fp)
{
    fprintf(fp,
            "usage: ./259707_01 N\n"
            "  A259707 の n = 1..N 行を計算し、" OUT_PATH " に「i T」形式で保存する。\n"
            "  1 <= N <= %d。保存済みの値は計算し直して照合し、N より後ろの行は残す。\n",
            MAXN);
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

    acquire_lock();
    load_saved();
    if (nsaved > 0) fprintf(stderr, "loaded %zu saved terms; they will be re-verified\n", nsaved);

    size_t pos = 0; /* これまでの項数 */
    for (int n = 1; n <= N; n++) {
        int len = compute_row(n);
        if (pos < nsaved) {
            /* 保存済みの範囲: 照合する */
            size_t avail = nsaved - pos;
            size_t m = avail < (size_t)len ? avail : (size_t)len;
            for (size_t i = 0; i < m; i++) {
                if (saved[pos + i] != cnt[i]) {
                    fprintf(stderr,
                            "error: saved term %zu (row %d, k=%zu) is %" PRIu64
                            " but computed %" PRIu64 "; file left unchanged\n",
                            pos + i + 1, n, i, saved[pos + i], cnt[i]);
                    return EXIT_FAILURE;
                }
            }
            if (avail < (size_t)len) {
                fprintf(stderr, "error: %s ends in the middle of row %d; file left unchanged\n",
                        OUT_PATH, n);
                return EXIT_FAILURE;
            }
            fprintf(stderr, "row %d: verified (%d terms)\n", n, len);
        } else {
            /* 新しい行: 追加して保存する */
            for (int i = 0; i < len; i++) push_saved(cnt[i]);
            write_all();
            fprintf(stderr, "row %d: computed and saved (%d terms, total %zu)\n", n, len, nsaved);
        }
        for (int i = 0; i < len; i++) {
            if (printf("%zu %" PRIu64 "\n", pos + (size_t)i + 1, cnt[i]) < 0) die("printf failed");
        }
        if (fflush(stdout) != 0) die_errno("fflush stdout");
        pos += (size_t)len;
    }
    if (nsaved > pos)
        fprintf(stderr, "kept %zu saved terms beyond row %d\n", nsaved - pos, N);
    return EXIT_SUCCESS;
}
