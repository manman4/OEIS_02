import A281648Lean.Definitions
import Mathlib.Tactic.Ring

open Finset

namespace A281648Lean

/-- Coprime rational denominators cannot cancel on addition. -/
theorem den_add_of_coprime (a b : ℚ) (h : a.den.Coprime b.den) :
    (a + b).den = a.den * b.den := by
  apply Nat.dvd_antisymm (Rat.add_den_dvd a b)
  apply h.mul_dvd_of_dvd_of_dvd
  · apply h.dvd_of_dvd_mul_right
    simpa using Rat.sub_den_dvd (a + b) b
  · apply h.symm.dvd_of_dvd_mul_right
    simpa [add_comm] using Rat.sub_den_dvd (a + b) a

theorem den_sum_prime_reciprocals (s : Finset ℕ)
    (hs : ∀ p ∈ s, Nat.Prime p) :
    (∑ p ∈ s, (1 : ℚ) / p).den = ∏ p ∈ s, p := by
  induction s using Finset.induction_on with
  | empty => simp
  | @insert p s hps ih =>
    have hp : Nat.Prime p := hs p (by simp)
    have hs' : ∀ q ∈ s, Nat.Prime q := fun q hq => hs q (by simp [hq])
    rw [Finset.sum_insert hps, Finset.prod_insert hps,
      den_add_of_coprime, ih hs']
    · simp [hp.ne_zero]
    · rw [ih hs']
      simp only [one_div, Rat.inv_natCast_den_of_pos hp.pos]
      apply Nat.Coprime.prod_right
      intro q hq
      exact (Nat.coprime_primes hp (hs' q hq)).mpr (by
        intro he
        exact hps (he ▸ hq))

/-- The von Staudt–Clausen denominator, derived from Mathlib's integer correction sum. -/
theorem bernoulli_denominator (n : ℕ) :
    (bernoulli (2 * n)).den =
      ∏ p ∈ (range (2 * n + 2)).filter
        (fun p => Nat.Prime p ∧ p - 1 ∣ 2 * n), p := by
  obtain ⟨z, hz⟩ := Bernoulli.vonStaudt_clausen n
  have he : bernoulli (2 * n) = (z : ℚ) -
      ∑ p ∈ (range (2 * n + 2)).filter
        (fun p => Nat.Prime p ∧ p - 1 ∣ 2 * n), (1 : ℚ) / p := by
    rw [hz]
    ring
  rw [he, Rat.intCast_sub_den]
  apply den_sum_prime_reciprocals
  intro p hp
  exact (mem_filter.mp hp).2.1

end A281648Lean
