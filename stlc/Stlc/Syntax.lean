namespace Stlc

inductive Ty where
  | bool : Ty
  | arr  : Ty → Ty → Ty
  deriving Repr, DecidableEq

infixr:60 " ⇒ " => Ty.arr

inductive Term where
  | var : Nat → Term
  | abs : Ty → Term → Term
  | app : Term → Term → Term
  | tru : Term
  | fls : Term
  | ite : Term → Term → Term → Term
  deriving Repr, DecidableEq

end Stlc
