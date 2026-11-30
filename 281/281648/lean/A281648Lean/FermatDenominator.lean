import A281648Lean.BernoulliDenominator

open Finset Nat

namespace A281648Lean

theorem bernoulli_power_denominator (k : ℕ) :
    (bernoulli (2 * 2 ^ k)).den = 2 * oddDenom k := by
  let t := (range (k + 2)).filter
    (fun j => 2 ^ j ≤ k + 1 ∧ Nat.Prime (fermatNumber j))
  let s := (range (2 * 2 ^ k + 2)).filter
    (fun p => Nat.Prime p ∧ p - 1 ∣ 2 * 2 ^ k)
  have hpow : 2 * 2 ^ k = 2 ^ (k + 1) := by rw [pow_succ, mul_comm]
  have hs : s = insert 2 (t.image fermatNumber) := by
    ext p
    simp only [s, mem_filter, mem_range, mem_insert, mem_image]
    constructor
    · rintro ⟨hpbound, hp, hd⟩
      by_cases hp2 : p = 2
      · exact Or.inl hp2
      · right
        rw [hpow] at hd
        obtain ⟨e, he, hpe⟩ := (Nat.dvd_prime_pow Nat.prime_two).mp hd
        have hps : p = 2 ^ e + 1 := by have := hp.two_le; omega
        have he0 : e ≠ 0 := by intro h; simp [h] at hps; omega
        obtain ⟨j, hj⟩ := pow_of_pow_add_prime (a := 2) (by decide) he0 (hps ▸ hp)
        have hpf : p = fermatNumber j := by simp [fermatNumber, ← hj, hps]
        refine ⟨j, ?_, hpf.symm⟩
        apply mem_filter.mpr
        refine ⟨mem_range.mpr ?_, ?_, ?_⟩
        · have hjbound := j.lt_two_pow_self
          rw [hj] at he
          omega
        · rwa [← hj]
        · rwa [← hpf]
    · rintro (rfl | ⟨j, hj, rfl⟩)
      · refine ⟨?_, Nat.prime_two, ?_⟩
        · have : 0 < 2 ^ k := by positivity
          omega
        · simp
      · obtain ⟨hjrange, hje, hjp⟩ := mem_filter.mp hj
        refine ⟨?_, hjp, ?_⟩
        · have hle := Nat.pow_le_pow_right (by decide : 0 < 2) hje
          rw [← hpow] at hle
          dsimp [fermatNumber]
          omega
        · rw [fermatNumber, Nat.add_sub_cancel, hpow]
          exact pow_dvd_pow 2 hje
  have hn : 2 ∉ t.image fermatNumber := by
    intro h
    obtain ⟨j, _, hj⟩ := mem_image.mp h
    have := two_lt_fermatNumber j
    omega
  rw [bernoulli_denominator]
  change (∏ p ∈ s, p) = 2 * oddDenom k
  rw [hs, prod_insert hn, prod_image (fun a _ b _ h => fermatNumber_injective h)]
  congr 1
  dsimp [t, oddDenom, fermatFactor]
  rw [Finset.prod_filter]

end A281648Lean
