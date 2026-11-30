import A281648Lean.NumeratorBridge

namespace A281648Lean

/-- The actual reduced Bernoulli numerator has the Fermat-product residue. -/
theorem a281648_pow_two_eq (k : ℕ) :
    a281648 (2 ^ k) = ((oddDenom k % 2 ^ k : ℕ) : ℤ) := by
  by_cases hk : k = 0
  · subst k
    simp [a281648]
  · have he := bernoulli_num_mod (k := k) (by omega)
    unfold a281648
    simpa only [Nat.cast_pow, Nat.cast_ofNat, Int.natCast_emod] using he

/-- Complete classification for nonnegative exponents. -/
theorem a281648_pow_two_iff (k : ℕ) :
    a281648 (2 ^ k) = (2 : ℤ) ^ k - 1 ↔ k ≤ 32 := by
  rw [a281648_pow_two_eq]
  have hp : 1 ≤ (2 : ℕ) ^ k := Nat.one_le_pow k 2 (by decide)
  have he : ((2 ^ k - 1 : ℕ) : ℤ) = (2 : ℤ) ^ k - 1 := by
    rw [Nat.cast_sub hp]
    simp
  rw [← he, Int.natCast_inj]
  exact oddDenom_pred_iff k

theorem a281648_two_pow_thirty_three :
    a281648 (2 ^ 33) = (2 : ℤ) ^ 32 - 1 := by
  rw [a281648_pow_two_eq, oddDenom_thirty_three]
  norm_num

theorem a281648_two_pow_thirty_three_ne :
    a281648 (2 ^ 33) ≠ (2 : ℤ) ^ 33 - 1 := by
  rw [a281648_two_pow_thirty_three]
  norm_num

end A281648Lean
