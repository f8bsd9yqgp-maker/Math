import Mathlib

open Finset
open scoped BigOperators

set_option maxHeartbeats 2000000

namespace CrossIntersectingFamilies

variable {X : Type*} [DecidableEq X]

def Meets (S T : Finset X) : Prop :=
  ∃ x, x ∈ S ∧ x ∈ T

def Intersecting (F : Finset (Finset X)) : Prop :=
  ∀ S ∈ F, ∀ T ∈ F, Meets S T

def CrossIntersecting {k : ℕ}
    (A : Fin k → Finset (Finset X)) : Prop :=
  ∀ i j, i ≠ j →
    ∀ S ∈ A i, ∀ T ∈ A j, Meets S T

theorem meets_symm {S T : Finset X}
    (h : Meets S T) : Meets T S := by
  obtain ⟨x, hx, hy⟩ := h
  exact ⟨x, hy, hx⟩

/-- Universal rank-based upper bound for the sum
of the sizes of cross-intersecting families. -/
theorem rank_upper_bound
    (H : Finset (Finset X))
    (k r a : ℕ)
    (A : Fin k → Finset (Finset X))
    (hr : r ≤ k)
    (hRank : ∀ S ∈ H, S.card ≤ r)
    (hSub : ∀ i, A i ⊆ H)
    (hCross : CrossIntersecting A)
    (hAlpha : ∀ F : Finset (Finset X),
      F ⊆ H → Intersecting F → F.card ≤ a) :
    (∑ i, (A i).card) ≤ max H.card (k * a) := by
  classical

  let U := (univ : Finset (Fin k)).biUnion A

  let C := H.filter
    (fun S => ∃ i j : Fin k,
      i ≠ j ∧ S ∈ A i ∧ S ∈ A j)

  let B := fun i : Fin k => A i \ C

  have hUH : U ⊆ H := by
    intro S hS
    obtain ⟨i, _, hi⟩ := mem_biUnion.mp hS
    exact hSub i hi

  have hCU : C ⊆ U := by
    intro S hS
    obtain ⟨_, i, j, hij, hi, hj⟩ :=
      mem_filter.mp hS
    exact mem_biUnion.mpr ⟨i, mem_univ i, hi⟩

  have hUC : ∀ S ∈ U, ∀ T ∈ C, Meets S T := by
    intro S hS T hT
    obtain ⟨i, _, hi⟩ := mem_biUnion.mp hS
    obtain ⟨_, j, l, hjl, hj, hl⟩ :=
      mem_filter.mp hT
    by_cases h : i = j
    · have hil : i ≠ l := by
        intro e
        apply hjl
        exact h.symm.trans e
      exact hCross i l hil S hi T hl
    · exact hCross i j h S hi T hj

  have hCI : Intersecting C := by
    intro S hS T hT
    exact hUC S (hCU hS) T hT

  have hCH : C ⊆ H := by
    intro S hS
    exact (mem_filter.mp hS).1

  have hCa : C.card ≤ a :=
    hAlpha C hCH hCI

  have hDisj :
      (↑(univ : Finset (Fin k)) :
        Set (Fin k)).PairwiseDisjoint B := by
    intro i hi j hj hij
    apply Finset.disjoint_left.mpr
    intro S hSi hSj
    have hi' := mem_sdiff.mp hSi
    have hj' := mem_sdiff.mp hSj
    apply hi'.2
    apply mem_filter.mpr
    exact ⟨hSub i hi'.1, i, j,
      hij, hi'.1, hj'.1⟩

  have hBU :
      (univ : Finset (Fin k)).biUnion B
        ⊆ U \ C := by
    intro S hS
    obtain ⟨i, _, hi⟩ := mem_biUnion.mp hS
    have hh := mem_sdiff.mp hi
    exact mem_sdiff.mpr
      ⟨mem_biUnion.mpr
        ⟨i, mem_univ i, hh.1⟩, hh.2⟩

  have hBsum :
      (∑ i, (B i).card) ≤ (U \ C).card := by
    calc
      (∑ i, (B i).card) =
          ((univ : Finset (Fin k)).biUnion B).card :=
        (Finset.card_biUnion hDisj).symm
      _ ≤ (U \ C).card :=
        Finset.card_le_card hBU

  have hCount :
      (∑ i, (A i).card) ≤
        (U \ C).card + k * C.card := by
    calc
      (∑ i, (A i).card) ≤
          ∑ i, ((B i).card + C.card) := by
        apply Finset.sum_le_sum
        intro i hi
        exact Finset.card_le_card_sdiff_add_card
      _ = (∑ i, (B i).card) + k * C.card := by
        rw [Finset.sum_add_distrib]
        simp
      _ ≤ (U \ C).card + k * C.card :=
        Nat.add_le_add_right hBsum _

  by_cases hEmpty : C = ∅

  · have hSize : U.card ≤ H.card :=
      Finset.card_le_card hUH
    have hSmall :
        (∑ i, (A i).card) ≤ U.card := by
      simpa [hEmpty] using hCount
    exact le_trans hSmall
      (le_trans hSize (le_max_left _ _))

  · obtain ⟨P, hP⟩ :=
      Finset.nonempty_iff_ne_empty.mpr hEmpty

    let D := fun x : X =>
      (U \ C).filter (fun S => x ∈ S)

    have hCover :
        U \ C ⊆ P.biUnion D := by
      intro S hS
      have hSU := (mem_sdiff.mp hS).1
      obtain ⟨x, hxS, hxP⟩ :=
        hUC S hSU P hP
      exact mem_biUnion.mpr
        ⟨x, hxP, mem_filter.mpr ⟨hS, hxS⟩⟩

    have hDcard : ∀ x : X,
        (D x).card ≤ a - C.card := by
      intro x

      have hDH : D x ⊆ H := by
        intro S hS
        exact hUH
          (mem_sdiff.mp (mem_filter.mp hS).1).1

      have hUnionH : D x ∪ C ⊆ H := by
        intro S hS
        rcases mem_union.mp hS with h | h
        · exact hDH h
        · exact hCH h

      have hUnionI :
          Intersecting (D x ∪ C) := by
        intro S hS T hT
        rcases mem_union.mp hS with hs | hs
        · rcases mem_union.mp hT with ht | ht
          · exact ⟨x,
              (mem_filter.mp hs).2,
              (mem_filter.mp ht).2⟩
          · exact hUC S
              (mem_sdiff.mp
                (mem_filter.mp hs).1).1 T ht
        · rcases mem_union.mp hT with ht | ht
          · exact meets_symm
              (hUC T
                (mem_sdiff.mp
                  (mem_filter.mp ht).1).1 S hs)
          · exact hCI S hs T ht

      have hDC : Disjoint (D x) C := by
        apply Finset.disjoint_left.mpr
        intro S hs hc
        exact (mem_sdiff.mp
          (mem_filter.mp hs).1).2 hc

      have hBound :=
        hAlpha (D x ∪ C) hUnionH hUnionI

      rw [Finset.card_union_of_disjoint hDC]
        at hBound
      omega

    have hCoverCard :
        (U \ C).card ≤
          P.card * (a - C.card) := by
      calc
        (U \ C).card ≤ (P.biUnion D).card :=
          Finset.card_le_card hCover
        _ ≤ ∑ x ∈ P, (D x).card :=
          Finset.card_biUnion_le
        _ ≤ ∑ x ∈ P, (a - C.card) := by
          apply Finset.sum_le_sum
          intro x hx
          exact hDcard x
        _ = P.card * (a - C.card) := by
          simp

    have hPk : P.card ≤ k :=
      le_trans (hRank P (hCH hP)) hr

    have hFinal :
        (U \ C).card ≤ k * (a - C.card) :=
      le_trans hCoverCard
        (Nat.mul_le_mul_right _ hPk)

    have hTotal :
        (∑ i, (A i).card) ≤ k * a := by
      calc
        (∑ i, (A i).card) ≤
            (U \ C).card + k * C.card := hCount
        _ ≤ k * (a - C.card) + k * C.card :=
          Nat.add_le_add_right hFinal _
        _ = k * a := by
          rw [← Nat.mul_add]
          congr 1
          omega

    exact le_trans hTotal (le_max_right _ _)

/-- The exact maximum is attained by either one
copy of the ambient family and empty remaining
families, or identical maximum intersecting families. -/
theorem rank_exact_maximum
    (H : Finset (Finset X))
    (k r a : ℕ)
    (hk : 0 < k)
    (hr : r ≤ k)
    (hRank : ∀ S ∈ H, S.card ≤ r)
    (hAlpha : ∀ F : Finset (Finset X),
      F ⊆ H → Intersecting F → F.card ≤ a)
    (hExists : ∃ F : Finset (Finset X),
      F ⊆ H ∧ Intersecting F ∧ F.card = a) :
    (∀ A : Fin k → Finset (Finset X),
      (∀ i, A i ⊆ H) →
      CrossIntersecting A →
      (∑ i, (A i).card) ≤ max H.card (k * a))
    ∧
    (∃ A : Fin k → Finset (Finset X),
      (∀ i, A i ⊆ H) ∧
      CrossIntersecting A ∧
      (∑ i, (A i).card) = max H.card (k * a)) := by
  classical
  constructor

  · intro A hSub hCross
    exact rank_upper_bound H k r a A
      hr hRank hSub hCross hAlpha

  · by_cases h : H.card ≤ k * a

    · obtain ⟨F, hF, hFI, hFa⟩ := hExists
      refine ⟨fun _ => F, ?_, ?_, ?_⟩
      · intro i
        exact hF
      · intro i j hij S hs T ht
        exact hFI S hs T ht
      · rw [max_eq_right h]
        simp [hFa]

    · let z : Fin k := ⟨0, hk⟩
      let A : Fin k → Finset (Finset X) :=
        fun i => if i = z then H else ∅

      refine ⟨A, ?_, ?_, ?_⟩

      · intro i
        by_cases hi : i = z
        · simp [A, hi]
        · simp [A, hi]

      · intro i j hij S hs T ht
        have hi : i = z := by
          by_contra hn
          simp [A, hn] at hs
        have hj : j = z := by
          by_contra hn
          simp [A, hn] at ht
        exact False.elim (hij (hi.trans hj.symm))

      · have hm : k * a ≤ H.card := by omega
        rw [max_eq_left hm]
        calc
          (∑ i, (A i).card) =
              ∑ i : Fin k,
                if i = z then H.card else 0 := by
            apply Finset.sum_congr rfl
            intro i hi
            by_cases he : i = z <;> simp [A, he]
          _ = H.card := by simp

end CrossIntersectingFamilies

#print axioms CrossIntersectingFamilies.rank_upper_bound
#print axioms CrossIntersectingFamilies.rank_exact_maximum
