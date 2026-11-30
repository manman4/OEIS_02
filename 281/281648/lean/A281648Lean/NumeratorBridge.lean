import A281648Lean.PowerCongruence
import A281648Lean.FermatDenominator
import A281648Lean.FermatProducts
import Mathlib.Data.Int.ModEq

namespace A281648Lean

theorem int_dvd_two_pow_of_mem {z : ℤ} {r : ℕ}
    (h : (z : ℚ) / (2 : ℚ) ^ r ∈ twoIntegrals) : (2 : ℤ) ^ r ∣ z := by
  let x : ℚ := (z : ℚ) / (2 : ℚ) ^ r
  have hd : x.den ∣ 2 ^ r := by
    apply Int.natCast_dvd_natCast.mp
    simpa [x, Rat.divInt_eq_div] using Rat.den_dvd z ((2 : ℤ) ^ r)
  obtain ⟨e, _, he⟩ := (Nat.dvd_prime_pow Nat.prime_two).mp hd
  have he0 : e = 0 := by
    by_contra hn
    have hn' : 1 ≤ e := by omega
    have hh : ¬ 2 ∣ x.den := (mem_twoIntegrals_iff x).mp h
    apply hh
    rw [he]
    exact dvd_trans (by norm_num : (2 : ℕ) ∣ 2 ^ 1) (pow_dvd_pow (2 : ℕ) hn')
  have hden : x.den = 1 := by simp [he, he0]
  apply (Rat.den_div_intCast_eq_one_iff z ((2 : ℤ) ^ r) (by positivity)).mp
  simpa [x] using hden

/-- Bridge from the rational Bernoulli congruence to its reduced integer numerator. -/
theorem bernoulli_num_mod {k : ℕ} (hk : 1 ≤ k) :
    (bernoulli (2 * 2 ^ k)).num % (2 : ℤ) ^ k =
      (oddDenom k : ℤ) % (2 : ℤ) ^ k := by
  let b := bernoulli (2 * 2 ^ k)
  let q := oddDenom k
  have hq : (q : ℚ) ≠ 0 := by
    exact_mod_cast (ne_of_gt (oddDenom_pos k))
  have hb : 2 * b = (b.num : ℚ) / q := by
    have hden : b.den = 2 * q := bernoulli_power_denominator k
    conv_lhs => rw [← b.num_div_den]
    rw [hden]
    push_cast
    field_simp
  have hc := bernoulli_power_congruence (s := k + 1) (by omega)
  have hindex : 2 ^ (k + 1) = 2 * 2 ^ k := by rw [pow_succ, mul_comm]
  rw [hindex] at hc
  have hh := twoIntegrals.mul_mem (natCast_mem twoIntegrals q) hc
  have he : (q : ℚ) * ((2 * b - 1) / (2 : ℚ) ^ (k + 1 + 1)) =
      ((b.num - (q : ℤ) : ℤ) : ℚ) / (2 : ℚ) ^ (k + 2) := by
    rw [hb]
    push_cast
    field_simp
  change (q : ℚ) * ((2 * b - 1) / (2 : ℚ) ^ (k + 1 + 1)) ∈ twoIntegrals at hh
  rw [he] at hh
  have hd := int_dvd_two_pow_of_mem hh
  have hd' : (2 : ℤ) ^ k ∣ b.num - (q : ℤ) :=
    (pow_dvd_pow 2 (by omega : k ≤ k + 2)).trans hd
  exact (Int.modEq_iff_dvd.mpr (by simpa using dvd_neg.mpr hd') :
    Int.ModEq ((2 : ℤ) ^ k) b.num (q : ℤ))

end A281648Lean
