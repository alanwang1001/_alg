# Simply Typed Lambda Calculus (STLC) in Lean 4

使用 Lean 4 形式化實作的 Simply Typed Lambda Calculus（含 `Bool` 與 `if-then-else`），採用 De Bruijn indices 處理變數綁定，並完成小步操作語意與型別安全（Type Soundness）的形式化證明。

## 專案結構

- `Stlc/Syntax.lean`：定義型別（`Ty`）與採用 De Bruijn indices 的語法（`Term`）
- `Stlc/Subst.lean`：實作自由變數位移（`shift`）與避免變數捕獲的替換（`subst`）
- `Stlc/Semantics.lean`：定義值（`IsValue`）與 Call-by-Value 單步歸約（`Step`）
- `Stlc/Typing.lean`：定義型別環境（`Context`）與型別推導規則（`HasType`）
- `Stlc/Soundness.lean`：完成以下核心定理與引理的無 `sorry` 證明
  - `canonical_bool` / `canonical_arr`（Canonical Forms）
  - `progress`（良型別封閉項不會卡住）
  - `weakening` / `substitution`（位移與替換引理）
  - `preservation`（歸約前後型別不變）

## 建置與驗證

確認已安裝 Lean 4（透過 `elan`），在專案根目錄執行：

```bash
lake build
