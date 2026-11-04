# A259707: T(n,k) = number of permutations of n elements which have k overlaps.
#
# 定義（掲載データ n=2..7 と一致を確認済み）:
#   1 から始まる順列 (1, p2, ..., pn) を考え、隣り合う値を弧で結ぶ。
#   弧は上・下・上・下… と交互に描き、同じ側で交差する弧のペアを「重なり」と数える。
#   T(1,0) = 1（弧がないので重なり 0）。
#
# 使い方: ruby 259707_01.rb N
#   n = 1..N の行を flatten して出力する。

def row(n)
  return [1] if n <= 2
  cnt  = Hash.new(0)
  used = Array.new(n + 1, false)
  lo   = Array.new(n)
  hi   = Array.new(n)
  used[1] = true

  dfs = lambda do |len, last, ov|
    if len == n
      cnt[ov] += 1
      return
    end
    e = len - 1                       # 新しい弧の番号（0 始まり）
    (2..n).each do |v|
      next if used[v]
      a, b = last < v ? [last, v] : [v, last]
      add = 0
      j = e - 2                       # 同じ側の弧は e-2, e-4, ...
      while j >= 0
        p, q = lo[j], hi[j]
        add += 1 if (p < a && a < q && q < b) || (a < p && p < b && b < q)
        j -= 2
      end
      lo[e] = a
      hi[e] = b
      used[v] = true
      dfs.call(len + 1, v, ov + add)
      used[v] = false
    end
  end

  dfs.call(1, 1, 0)
  (0..cnt.keys.max).map { |k| cnt[k] }
end

n_max = (ARGV[0] || 10).to_i
ary = (1..n_max).map { |n| row(n) }
puts ary.flatten.join(', ')
