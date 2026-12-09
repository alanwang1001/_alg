import Stlc.Semantics
import Stlc.Typing

namespace Stlc

-- 1. Canonical Forms (Bool)
theorem canonical_bool {v : Term} (hv : IsValue v) (ht : [] ⊢ v : .bool) :
    v = .tru ∨ v = .fls := by
  cases hv with
  | abs => cases ht
  | tru => exact Or.inl rfl
  | fls => exact Or.inr rfl

-- 2. Canonical Forms (Arrow)
theorem canonical_arr {v : Term} {τ1 τ2 : Ty} (hv : IsValue v) (ht : [] ⊢ v : (τ1 ⇒ τ2)) :
    ∃ body, v = .abs τ1 body := by
  cases hv with
  | abs =>
    cases ht
    exact ⟨_, rfl⟩
  | tru => cases ht
  | fls => cases ht

-- 3. Progress 定理
theorem progress {t : Term} {τ : Ty} (ht : [] ⊢ t : τ) :
    IsValue t ∨ ∃ t', t ⟶ t' := by
  generalize hΓ : ([] : Context) = Γ at ht
  induction ht with
  | var h =>
    subst hΓ
    simp at h
  | abs _ => exact Or.inl .abs
  | tru => exact Or.inl .tru
  | fls => exact Or.inl .fls
  | app ht1 ht2 ih1 ih2 =>
    subst hΓ
    rcases ih1 rfl with hv1 | ⟨t1', hs1⟩
    · rcases ih2 rfl with hv2 | ⟨t2', hs2⟩
      · rcases canonical_arr hv1 ht1 with ⟨body, rfl⟩
        exact Or.inr ⟨_, .appAbs hv2⟩
      · exact Or.inr ⟨_, .app2 hv1 hs2⟩
    · exact Or.inr ⟨_, .app1 hs1⟩
  | ite ht1 _ _ ih1 _ _ =>
    subst hΓ
    rcases ih1 rfl with hv1 | ⟨t1', hs1⟩
    · rcases canonical_bool hv1 ht1 with rfl | rfl
      · exact Or.inr ⟨_, .iteTru⟩
      · exact Or.inr ⟨_, .iteFls⟩
    · exact Or.inr ⟨_, .iteCond hs1⟩

-- 4. Weakening 引理
theorem weakening {Γ1 Γ2 : Context} {t : Term} {τ τ' : Ty}
    (ht : (Γ1 ++ Γ2) ⊢ t : τ) :
    (Γ1 ++ [τ'] ++ Γ2) ⊢ (shift Γ1.length t) : τ := by
  generalize hΓ : Γ1 ++ Γ2 = Γ at ht
  induction ht generalizing Γ1 with
  | @var _ x _ h =>
    subst hΓ
    simp only [shift]
    split
    · rename_i hlt
      apply HasType.var
      rw [List.append_assoc, List.getElem?_append_left hlt]
      rw [List.getElem?_append_left hlt] at h
      exact h
    · rename_i hge
      apply HasType.var
      have hge' : Γ1.length ≤ x := Nat.le_of_not_lt hge
      rw [List.append_assoc, List.getElem?_append_right (by omega)]
      rw [List.getElem?_append_right hge'] at h
      have hidx : x + 1 - Γ1.length = (x - Γ1.length) + 1 := by omega
      rw [hidx]
      simpa using h
  | abs _ ih =>
    exact HasType.abs (ih (Γ1 := _ :: Γ1) (by simp [hΓ]))
  | app _ _ ih1 ih2 =>
    exact HasType.app (ih1 hΓ) (ih2 hΓ)
  | tru => exact HasType.tru
  | fls => exact HasType.fls
  | ite _ _ _ ih1 ih2 ih3 =>
    exact HasType.ite (ih1 hΓ) (ih2 hΓ) (ih3 hΓ)

-- 5. Substitution 引理
theorem substitution {Γ1 Γ2 : Context} {t s : Term} {τ τs : Ty}
    (ht : (Γ1 ++ [τs] ++ Γ2) ⊢ t : τ)
    (hs : (Γ1 ++ Γ2) ⊢ s : τs) :
    (Γ1 ++ Γ2) ⊢ (subst Γ1.length s t) : τ := by
  generalize hΓ : Γ1 ++ [τs] ++ Γ2 = Γ at ht
  induction ht generalizing Γ1 s with
  | @var _ x _ h =>
    subst hΓ
    simp only [subst]
    split
    · rename_i heq
      have hxeq : x = Γ1.length := beq_iff_eq.mp heq
      subst hxeq
      rw [List.append_assoc, List.getElem?_append_right (Nat.le_refl _)] at h
      simp at h
      subst h
      exact hs
    · split
      · rename_i hne hgt
        apply HasType.var
        rw [List.append_assoc, List.getElem?_append_right (by omega)] at h
        have hidx : x - Γ1.length = (x - 1 - Γ1.length) + 1 := by omega
        rw [hidx] at h
        rw [List.getElem?_append_right (by omega)]
        simpa using h
      · rename_i hne hngt
        have hlt : x < Γ1.length := by
          have : x ≠ Γ1.length := by intro he; exact hne (beq_iff_eq.mpr he)
          omega
        apply HasType.var
        rw [List.append_assoc, List.getElem?_append_left hlt] at h
        rw [List.getElem?_append_left hlt]
        exact h
  | abs _ ih =>
    apply HasType.abs
    exact ih (Γ1 := _ :: Γ1) (s := shift 0 s) (weakening (Γ1 := []) (Γ2 := Γ1 ++ Γ2) hs) (by simp [hΓ])
  | app _ _ ih1 ih2 =>
    exact HasType.app (ih1 hs hΓ) (ih2 hs hΓ)
  | tru => exact HasType.tru
  | fls => exact HasType.fls
  | ite _ _ _ ih1 ih2 ih3 =>
    exact HasType.ite (ih1 hs hΓ) (ih2 hs hΓ) (ih3 hs hΓ)

-- 6. Preservation 定理
theorem preservation {Γ : Context} {t t' : Term} {τ : Ty}
    (ht : Γ ⊢ t : τ) (hs : t ⟶ t') :
    Γ ⊢ t' : τ := by
  induction ht generalizing t' with
  | var _ => cases hs
  | abs _ => cases hs
  | tru => cases hs
  | fls => cases hs
  | app ht1 ht2 ih1 ih2 =>
    cases hs with
    | appAbs _ =>
      cases ht1 with
      | abs hbody =>
        exact substitution (Γ1 := []) hbody ht2
    | app1 hs1 =>
      exact HasType.app (ih1 hs1) ht2
    | app2 _ hs2 =>
      exact HasType.app ht1 (ih2 hs2)
  | ite ht1 ht2 ht3 ih1 _ _ =>
    cases hs with
    | iteTru => exact ht2
    | iteFls => exact ht3
    | iteCond hs1 =>
      exact HasType.ite (ih1 hs1) ht2 ht3

end Stlc
