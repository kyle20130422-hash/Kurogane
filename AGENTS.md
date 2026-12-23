# AGENTS.md — KUROGANE Codex 工作規範

本檔是 Codex 在本儲存庫工作的常駐指示。開始任何工作前，先讀取 `CODEX_HANDOFF.md`，再讀取其中列出的相關設計文件。文件若與目前程式碼不一致，先判斷哪一方代表「已實作」；不要把規劃文件當成現有功能。

## 專案定位
- 正式產品是 `game/` 中的 Godot 4.8 Standard / GDScript 專案，目標為原生 Windows x64 遊戲，最終在 Steam 發行。
- 根目錄 `index.html` 是舊的 Canvas 2D 試驗原型，不是正式遊戲，不要把新功能只加在 HTML 原型。
- 不使用 Godot .NET 版，不引入 C# 或外部 .NET 執行階段。
- 使用 1920×1080、16:9 的基準畫布。Windows 成品預期為包含 EXE、PCK 和必要資源的正常遊戲資料夾，不要求單一 EXE。

## 協作方式
- 使用者不會繪畫，也不需要編寫 GDScript、手動建立節點或操作 Godot 編輯器。Codex 負責程式、場景、設定、原創美術整合、測試與打包。
- 不要要求使用者手動修改程式碼或 Godot 專案檔。一般只請使用者下載測試版、遊玩並回報問題。
- 使用繁體中文向使用者回報進度與操作說明；程式識別碼、資源 ID 和路徑採穩定英文命名。
- 使用者偏好直接推進工作；若可安全地作出合理決定，請自行執行，不要重複詢問已知資訊。
- 不要宣稱已完成、已測試或已輸出 Windows build，除非有實際成功的測試／建置結果。

## 修改規範
- 開始前先檢查目前分支、HEAD、工作目錄狀態與最近提交；不要覆蓋使用者未提交的變更，不要 force-push。
- 保留現有世界觀、房間 ID、主角外觀鎖定與設計文件；若需要改變已定案設計，先更新相應文件並清楚說明原因。
- 優先分成可驗證的小步驟：先跑匯入／解析，再跑場景 smoke test，再執行 Windows export。
- 場景和碰撞分離：背景圖不能代替碰撞；房間出口、入口 ID、世界狀態應可追蹤。
- 玩法邏輯與動畫呈現分離；角色動畫由遊戲狀態驅動，不讓視覺節點自行決定玩法狀態。
- 新增外掛前先確認必要性、授權、版本固定與 Godot 4.8 相容性；能用原生 Godot 功能就不加外掛。
- 所有原創素材記錄到 `ART_ASSET_REGISTER.md`：路徑、用途、狀態、製作方式／來源、清理檢查與是否實際進入遊戲。
- 暫用幾何圖形必須清楚標記為 prototype placeholder，不能冒稱正式美術。概念 moodboard 也不能當成正式遊戲背景或截圖。

## 驗證規範
- Godot 基準版本為 4.8 Standard。優先用 Godot console executable 執行 headless 驗證。
- 需要確認實際 exit code，並列出 log；不要因為只有版本 banner 就判定成功。
- Windows export preset 名稱目前是 `Windows Desktop`。以專案設定為準，驗證 preset 名稱和輸出位置。
- 預期輸出：`game/builds/windows/Kurogane.exe` 與 `game/builds/windows/Kurogane.pck`（若採外置 PCK）。建置前後檢查實際檔案是否存在。
- `.gitignore` 已忽略 `game/.godot/` 與 `game/builds/`；不要提交匯入快取或建置輸出。
- 每次有意義的程式變更都應跑相關測試；若環境無法執行 Godot，明確標記未驗證，不得假裝已通過。

## 目前第一優先（依最新 main 狀態）
- Godot 4.8 Windows CI 已修復並在 2026-12-22 多次成功；不要再照搬舊故障描述。
- 正式啟動入口為 `game/scenes/main.tscn`，應載入 SK-01 至 SK-03 的落櫻鎮路線。
- 舊戰鬥測試場保留在 `game/scenes/testing/combat_test_arena.tscn`，可用於驗證三 Boss、混沌浪人和秘技，不要覆蓋或刪除。
- 存檔由 Autoload `SaveGame` 管理，資料寫入 `user://kurogane_save_01.json`；SK-03 南町門息燈是目前唯一推進檢查點的位置。
- 房間 ID、連接與顯示名稱依 `WORLD_ATLAS.md`。本次只完成 SK-01、SK-02、SK-03，不可假稱 SK-04 已可探索。
- 角色、敵人、場景仍是程式化 placeholder。使用者曾要求圖片生成額度恢復前暫停生成正式圖片；不要主動生成圖片或將向量 placeholder 稱為正式美術。
- 每次變更仍須由 GitHub Actions 的 Godot 4.8 parser、main-scene smoke test 和 Windows export 實際確認。


## Character animation integration
- The current protagonist idle/walk atlas is `game/assets/characters/protagonist_idle_walk_atlas.svg`; do not overwrite or silently replace it.
- Keep the player visual router split: sprite atlas for grounded idle/walk, existing procedural fallback for combat / dash / hurt / heal / airborne until corresponding reviewed sprite animations exist.
- Keep the locked protagonist silhouette and gear: broad straw kasa, blank white mask, navy kimono with red trim, torn brown travel scarf, black hakama, leg wraps, sandals, one katana and one waist pouch. No heavy armor, skull mask, or dual blades.
