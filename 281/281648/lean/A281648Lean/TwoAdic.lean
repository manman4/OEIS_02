import A281648Lean.BernoulliDenominator
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

open Finset

namespace A281648Lean

/-- Rationals with odd denominator. -/
noncomputable abbrev twoIntegrals : Subring ℚ := (Rat.padicValuation 2).integer

theorem mem_twoIntegrals_iff (x : ℚ) : x ∈ twoIntegrals ↔ ¬ 2 ∣ x.den :=
  Rat.padicValuation_le_one_iff

theorem mem_twoIntegrals_of_val {x : ℚ} (hx : x ≠ 0)
    (h : 0 ≤ padicValRat 2 x) : x ∈ twoIntegrals := by
  change Rat.padicValuation 2 x ≤ 1
  simp only [Rat.padicValuation, Valuation.coe_mk, MonoidWithZeroHom.coe_mk,
    ZeroHom.coe_mk, if_neg hx, ← WithZero.exp_zero, WithZero.exp_le_exp]
  omega

theorem inv_odd_mem {n : ℕ} (hn : Odd n) : (n : ℚ)⁻¹ ∈ twoIntegrals := by
  apply (mem_twoIntegrals_iff _).mpr
  simp only [Rat.inv_natCast_den]
  split_ifs with h
  · decide
  · exact hn.not_two_dvd_nat

/-- Twice every even Bernoulli number has odd denominator. -/
theorem two_mul_bernoulli_mem (n : ℕ) : 2 * bernoulli (2 * n) ∈ twoIntegrals := by
  obtain ⟨z, hz⟩ := Bernoulli.vonStaudt_clausen n
  let s := (range (2 * n + 2)).filter
    (fun p => Nat.Prime p ∧ p - 1 ∣ 2 * n)
  have hs : (∑ p ∈ s, (2 : ℚ) / p) ∈ twoIntegrals := by
    apply twoIntegrals.sum_mem
    intro p hp
    have hprime : Nat.Prime p := (mem_filter.mp hp).2.1
    by_cases hp2 : p = 2
    · subst p
      norm_num
    · have hi : (p : ℚ)⁻¹ ∈ twoIntegrals := by
        apply (mem_twoIntegrals_iff _).mpr
        rw [Rat.inv_natCast_den_of_pos hprime.pos]
        intro hd
        exact hp2 ((Nat.prime_dvd_prime_iff_eq Nat.prime_two hprime).mp hd).symm
      exact twoIntegrals.mul_mem (natCast_mem twoIntegrals 2) hi
  have he : 2 * bernoulli (2 * n) = (2 : ℚ) * z - ∑ p ∈ s, (2 : ℚ) / p := by
    rw [hz]
    dsimp [s]
    rw [mul_add, Finset.mul_sum]
    simp only [mul_one_div]
    ring
  rw [he]
  exact twoIntegrals.sub_mem
    (twoIntegrals.mul_mem (natCast_mem twoIntegrals 2) (intCast_mem twoIntegrals z)) hs

/-- The elementary estimate `v₂(h) < h`, expressed without subtraction in valuations. -/
theorem power_div_mem {h : ℕ} (hh : 0 < h) :
    (2 : ℚ) ^ (h - 1) / h ∈ twoIntegrals := by
  have hv : padicValNat 2 h ≤ h - 1 := by
    have h1 := padicValNat_le_nat_log (p := 2) h
    have h2 := Nat.log_lt_self 2 (ne_of_gt hh)
    omega
  apply mem_twoIntegrals_of_val (by positivity)
  rw [padicValRat.div (by positivity) (by positivity),
    padicValRat.pow (by norm_num : (2 : ℚ) ≠ 0),
    show padicValRat 2 (2 : ℚ) = 1 from by
      simpa using (padicValRat.self (p := 2) (by decide)),
    padicValRat.of_nat]
  simp only [mul_one]
  exact sub_nonneg.mpr (by exact_mod_cast hv)

end A281648Lean
