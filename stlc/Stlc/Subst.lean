import Stlc.Syntax

namespace Stlc

/-- 將所有 >= cutoff (c) 的自由變數索引加 1 -/
def shift (c : Nat) : Term → Term
  | .var k        => if k < c then .var k else .var (k + 1)
  | .abs τ t      => .abs τ (shift (c + 1) t)
  | .app t1 t2    => .app (shift c t1) (shift c t2)
  | .tru          => .tru
  | .fls          => .fls
  | .ite t1 t2 t3 => .ite (shift c t1) (shift c t2) (shift c t3)

/-- 將索引 j 的變數替換為 s，並將大於 j 的自由變數索引減 1 -/
def subst (j : Nat) (s : Term) : Term → Term
  | .var k =>
    if k == j then s
    else if k > j then .var (k - 1)
    else .var k
  | .abs τ t      => .abs τ (subst (j + 1) (shift 0 s) t)
  | .app t1 t2    => .app (subst j s t1) (subst j s t2)
  | .tru          => .tru
  | .fls          => .fls
  | .ite t1 t2 t3 => .ite (subst j s t1) (subst j s t2) (subst j s t3)

/-- Beta 歸約專用：將最外層綁定變數 (index 0) 替換為 s -/
abbrev substTop (s : Term) (body : Term) : Term :=
  subst 0 s body

end Stlc
