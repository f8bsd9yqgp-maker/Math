# Exact maximum sum for cross-intersecting finite set families of bounded rank

Research note — 2 December 2026 (US Central time). AI-assisted derivation and formalization. Status: machine-checked theorem, bounded literature audit; no definitive priority or original open-problem-resolution claim.

## Statement

Let H be a finite family of finite sets, including possibly the empty set. Let r be a nonnegative integer such that every member of H has at most r elements. Define a as the maximum cardinality of a subfamily F of H such that S ∩ T is nonempty for every S,T in F, including S=T. Let k be a positive integer with k ≥ r. For cross-intersecting subfamilies A_1,...,A_k of H (empty subfamilies allowed), meaning S ∩ T is nonempty whenever S ∈ A_i, T ∈ A_j and i ≠ j, the exact maximum of the sum of their cardinalities is

**max(|H|, k a).**

## Proof

Let U be the union of the A_i and C be the members occurring in at least two of the A_i. Every member of U meets every member of C: one of the two indices witnessing membership of a member of C is different from the index witnessing membership of the member of U. In particular C is intersecting, including the self-intersection condition, so |C| ≤ a.

Every member of U outside C occurs exactly once. Thus the sum of the cardinalities of the A_i is at most |U minus C| + k|C|.

If C is empty, this is at most |H|. Otherwise choose P ∈ C. For each x ∈ P let D_x be the members of U minus C containing x. These families cover U minus C, since all members of U meet P. The disjoint union of D_x with C is intersecting: members of D_x meet at x, and every member of U meets all members of C. Therefore |D_x| + |C| ≤ a. Summing over P yields

|U minus C| ≤ |P|(a − |C|) ≤ k(a − |C|).

Adding k|C| gives the upper bound k a in this case. Both candidate values are attainable: take A_1=H and all other families empty, or take all A_i equal to a maximum intersecting subfamily. This proves the identity.

## Scope and comparison with prior work

Peter Borg, *The maximum sum and maximum product of sizes of cross-intersecting families*, arXiv:1102.0667v2 (2012 revision of 2011 preprint), https://arxiv.org/abs/1102.0667 :

- Theorem 1.1 treats k above a family-dependent threshold κ. Proposition 4.3 already provides an optimization reduction closely related to the repeated-member method here. No originality is claimed for that general reduction.
- Theorem 4.1 gives the same maximum formula for all k≥2 under its special hypothesis β(F,t)=l(F,t)/|F|. The present rank bound does not require that hypothesis.
- Concrete distinction: take H={{1,2,3},{1},{2},{3},{4}}. Here r=3, a=2, |H|=5. In Borg's β definition, the subfamily consisting of {1,2,3} and the three singleton subsets of it has one universally intersecting member and three other members, hence β(H,1)≤(2−1)/3=1/3<2/5. Thus the special hypothesis of Theorem 4.1 fails. The rank theorem nevertheless gives maximum sum 6 for k=3. This is a distinction of hypotheses, not proof that no other known theorem implies the result.

Related restricted-family results: Peter Borg, *Cross-intersecting subfamilies of levels of hereditary families*, Discrete Mathematics 343 (2020), 111900, https://doi.org/10.1016/j.disc.2020.111900 .

Searches by rank, maximum sum, arbitrary family, threshold, cross-intersection and graph analogues, together with targeted GitHub searches in f8bsd9yqgp-maker/Math, f8bsd9yqgp-maker/Solved-conjectures- and 1337isnot1337/solved-conjectures, did not identify an earlier explicit statement of the unrestricted rank identity. These searches are bounded; absence of a result is not conclusive evidence of priority. Differences in the treatment of the empty set and self-intersection should be noted when comparing conventions.

## Application to Borg's hereditary-family conjecture

For nontrivial hereditary H on an n-element ground set, let M be its largest star size. Chang, Liu and Liu reported a proof of Chvátal's conjecture on 16 September 2026, implying a=M: https://arxiv.org/abs/2609.19123 . A formalization of their work is available at https://github.com/boonsuan/chvatal .

Each nonempty member of H belongs to some star, so |H|≤1+nM≤(n+1)M since M≥1. For k≥n+1, the rank theorem gives sum≤kM, and AM–GM gives product≤M^k. Taking identical largest stars attains both bounds. This derives the statement in Peter Borg, *Cross-intersecting sub-families of hereditary families*, https://arxiv.org/abs/1103.3858 . The application uses previously established work and is not claimed to be the first resolution. The separate product conjecture for every k≥2 is not proved here.

## Lean verification record

The two declarations `CrossIntersectingFamilies.rank_upper_bound` and `CrossIntersectingFamilies.rank_exact_maximum` were checked in the Lean 4 web playground, according to screenshots provided by the researcher. Both `#print axioms` outputs list only `propext`, `Classical.choice`, and `Quot.sound`, with no `sorryAx`. Visible warnings concern a deprecated lemma name and an unused section variable, not proof errors. The source is in [Rank.lean](Rank.lean). The screenshot evidence does not independently establish the exact bytes of the editor contents or a pinned Lean/mathlib version; a fresh reproducible build is desirable. The hereditary-family application and literature-priority statements are not themselves certified by this Lean verification.

This note documents the theorem and proof with a public Git commit timestamp. It does not claim that a timestamp, Lean verification, or a bounded literature search establishes historical priority.
