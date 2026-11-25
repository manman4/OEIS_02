# A238710: T(n,k) = number of partitions of n into at least two parts
# whose maximal difference between consecutive parts is k (n >= 2, 0 <= k <= n-2).
#
# F_k(n) = number of partitions of n with >= 2 parts and all differences <= k.
# T(n,k) = F_k(n) - F_{k-1}(n), F_{-1} = 0.
#
# f[s][p] = number of partitions of s with largest part p, all differences <= k
#           (including the 1-part partition s = p).
# Build from the smallest part: removing the largest part p leaves a partition of s-p
# whose largest part q satisfies p-k <= q <= p, so
#   f[s][p] = [s == p] + sum_{q = max(1, p-k)}^{p} f[s-p][q].
# Then F_k(n) = sum_p f[n][p] - 1 (remove the 1-part partition n).

def count_le(k, n_max)
  f = Array.new(n_max + 1) { [] }
  pre = Array.new(n_max + 1) { [0] }   # pre[s][p] = f[s][1] + ... + f[s][p]
  res = Array.new(n_max + 1, 0)
  (1..n_max).each do |s|
    (1..s).each do |p|
      v = s == p ? 1 : 0
      r = s - p
      if r > 0
        hi = [p, r].min
        lo = [1, p - k].max
        v += pre[r][hi] - pre[r][lo - 1] if lo <= hi
      end
      f[s][p] = v
      pre[s][p] = pre[s][p - 1] + v
    end
    res[s] = pre[s][s] - 1
  end
  res
end

R = 141                       # rows 2..R  -> R*(R-1)/2 = 9870 terms
prev = Array.new(R + 1, 0)    # F_{-1}
tri = Array.new(R + 1) { [] }
(0..R - 2).each do |k|
  cur = count_le(k, R)
  (k + 2..R).each { |n| tri[n][k] = cur[n] - prev[n] }
  prev = cur
end

File.open('b238710_01.txt', 'w') do |out|
  i = 2                       # OFFSET 2
  (2..R).each do |n|
    (0..n - 2).each do |k|
      out.puts "#{i} #{tri[n][k]}"
      i += 1
    end
  end
end
