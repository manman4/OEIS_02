import A288989Lean.Recurrence
import Mathlib.Data.Int.ModEq
import Mathlib.Data.Rat.Lemmas
import Mathlib.RingTheory.Coprime.Lemmas

/-! The scaled numerator is coprime to the full denominator at every index. -/

namespace A288989

open Finset

/-- In (2), only the summand with c(1) survives modulo 691. -/
theorem scaled_step (n : ℕ) :
    scaled (n + 1) ≡ -65520 * scaled n [ZMOD 691] := by
  rw [scaled_recurrence, sum_range_succ']
  simp only [zero_add, c_one, pow_zero, mul_one, Nat.add_sub_cancel]
  have h₁ : (691 : ℤ) ^ (n + 1) * b (n + 1) ≡ 0 [ZMOD 691] :=
    Int.modEq_zero_iff_dvd.mpr (dvd_mul_of_dvd_left (dvd_pow_self _ (by omega)) _)
  have h₂ : (∑ j ∈ range n, c (j + 1 + 1) * 691 ^ (j + 1) * scaled (n + 1 - (j + 1 + 1))) ≡
      0 [ZMOD 691] := by
    apply Int.modEq_zero_iff_dvd.mpr
    apply dvd_sum
    intro j _
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_pow_self _ (by omega)) _) _
  simpa [neg_mul] using h₁.sub (h₂.add (Int.ModEq.refl (65520 * scaled n)))

theorem scaled_mod (n : ℕ) : scaled n ≡ 125 ^ n [ZMOD 691] := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ']
    exact (scaled_step n).trans ((show (-65520 : ℤ) ≡ 125 [ZMOD 691] by decide).mul ih)

theorem scaled_coprime (n : ℕ) : IsCoprime (scaled n) 691 := by
  have h : IsCoprime (125 : ℤ) 691 := by decide
  obtain ⟨t, ht⟩ := Int.modEq_iff_add_fac.mp (scaled_mod n).symm
  rw [ht]
  exact h.pow_left.add_mul_left_left t

/-- A288989 is the sequence of powers of 691, starting at n = 0. -/
theorem denominator (n : ℕ) : a n = 691 ^ n := by
  have h : IsCoprime (scaled n) (691 ^ n) := (scaled_coprime n).pow_right
  have hg := Int.isCoprime_iff_gcd_eq_one.mp h
  rw [Int.gcd_eq_natAbs_gcd_natAbs] at hg
  have hd := Rat.den_div_eq_of_coprime (a := scaled n) (b := 691 ^ n)
    (by positivity) (Nat.coprime_iff_gcd_eq_one.mpr hg)
  rw [a, r_eq_div]
  exact_mod_cast hd

end A288989
