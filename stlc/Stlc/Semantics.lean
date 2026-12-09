import Stlc.Subst

namespace Stlc

inductive IsValue : Term → Prop where
  | abs : IsValue (.abs τ t)
  | tru : IsValue .tru
  | fls : IsValue .fls

inductive Step : Term → Term → Prop where
  | appAbs  : IsValue v → Step (.app (.abs τ body) v) (substTop v body)
  | app1    : Step t1 t1' → Step (.app t1 t2) (.app t1' t2)
  | app2    : IsValue v1 → Step t2 t2' → Step (.app v1 t2) (.app v1 t2')
  | iteTru  : Step (.ite .tru t2 t3) t2
  | iteFls  : Step (.ite .fls t2 t3) t3
  | iteCond : Step t1 t1' → Step (.ite t1 t2 t3) (.ite t1' t2 t3)

infix:50 " ⟶ " => Step

end Stlc
