import Stlc.Syntax

namespace Stlc

abbrev Context := List Ty

inductive HasType : Context → Term → Ty → Prop where
  | var : Γ[x]? = some τ → HasType Γ (.var x) τ
  | abs : HasType (τ1 :: Γ) body τ2 → HasType Γ (.abs τ1 body) (τ1 ⇒ τ2)
  | app : HasType Γ t1 (τ1 ⇒ τ2) → HasType Γ t2 τ1 → HasType Γ (.app t1 t2) τ2
  | tru : HasType Γ .tru .bool
  | fls : HasType Γ .fls .bool
  | ite : HasType Γ t1 .bool → HasType Γ t2 τ → HasType Γ t3 τ → HasType Γ (.ite t1 t2 t3) τ

notation:40 Γ " ⊢ " t " : " τ => HasType Γ t τ

end Stlc
