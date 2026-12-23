# KUROGANE — Codex 記憶轉移包

**更新日期：** 2026-12-22  
**儲存庫：** https://github.com/kyle20130422-hash/Kurogane  
**分支：** `main`  
**產品名稱：** KUROGANE — 黒鉄  
**專案類型：** 原創 2D 橫向卷軸動作冒險／類銀河城  
**最終目標：** Godot 原生 Windows x64 遊戲，完成後在 Steam 發行。

> 這份檔案是交給 Codex 的專案記憶與執行指示。它不是完成品聲明。請先讀完，再檢查儲存庫實況，尤其確認目前 HEAD、CI 與尚未提交的變更。

---

## 1. Codex 接手任務

你現在接手 KUROGANE 的實際開發。不要只聊天、只補文件，或把根目錄 HTML 原型當成正式產品。請直接檢查並修改 GitHub 儲存庫中的 Godot 專案，建立可反覆測試的 Windows 遊戲版本。

### 接手後的第一輪工作順序

1. 檢查 `main` 最新 HEAD、工作樹狀態、最近提交，以及 GitHub Actions 最新執行結果。不要假設本檔案的 SHA 是最新的。
2. 閱讀本檔第 2 節的規範，以及下列主要文件：
   - `DESIGN_BIBLE.md`
   - `WORLD_ATLAS.md`
   - `STORY_AND_FACTIONS.md`
   - `MINOR_FACTIONS_AND_CIVILIZATIONS.md`
   - `BOSSES_AND_ENCOUNTERS.md`
   - `GAMEPLAY_AND_PROGRESSION.md`
   - `ART_DIRECTION.md`
   - `ART_PRODUCTION_PIPELINE.md`
   - `ART_ASSET_REGISTER.md`
   - `TECHNICAL_ARCHITECTURE.md`
   - `DEVELOPMENT_ROADMAP.md`
   - `STEAM_RELEASE_PLAN.md`
3. **先修復 Godot 4.8 Windows 自動建置。** 現有 CI 失敗，不能先宣稱已有可玩 EXE。
4. CI 可用後，將目前標題畫面骨架替換／擴充為落櫻鎮第一個可玩的垂直切片。
5. 建立原創主角美術與必要動畫；素材未完成時可先使用明確標記的 placeholder 來驗證玩法，但必須保留美術製作工作，不能把方塊人物當成最終成果。
6. 每一個可驗收里程碑都要跑 headless 驗證和 Windows export；成功後提供使用者測試版下載方式與簡短測試重點。

使用者已選擇以 Codex 進行 Godot 開發，不想把有限額度花在 Computer Use 反覆點擊編輯器。優先採用 Git、檔案編輯、Godot CLI、測試腳本和 CI。不要要求使用者開啟 Godot 或手動點節點，除非真的需要視覺確認且沒有其他方法。

---

## 2. 技術基準與產品結構

### 已定案
- Godot **4.8 Standard**，使用 **GDScript**；不用 .NET edition。
- 正式遊戲專案路徑：`game/`。
- 根目錄 `index.html`：早期瀏覽器 Canvas 原型，只供參考，不是正式 Steam 遊戲。
- 初始目標平台：Windows 10/11 x64。
- 畫面基準：1920×1080、16:9。
- Renderer：Compatibility（目前 `project.godot` 中的設定）。
- Windows 成品為正常資料夾：`Kurogane.exe`、`Kurogane.pck`（若 PCK 外置）與必要資源；不需要單一 EXE。
- Steam 是最終發行目標，但 Steamworks App、depot、正式商店頁目前尚未建立。先完成真正可玩的獨立遊戲。

### Godot 目前實際專案檔
- `game/project.godot`：config version 5，專案名稱 KUROGANE，版本 0.4.0，main scene 指向 `res://scenes/main.tscn`。
- `game/scenes/main.tscn`：目前只是 `Control` 標題畫面，有背景、標題、副標與狀態文字。
- `game/scripts/main.gd`：目前只有設定視窗標題 `KUROGANE — 黒鉄`。
- `game/export_presets.cfg`：目前只有初版 `Windows Desktop` preset，尚未成功驗證。
- `.github/workflows/godot-windows-build.yml`：有匯入、啟動 smoke test、Windows export、artifact upload 步驟，但實際執行仍失敗。
- `.gitignore`：已忽略 `game/.godot/`、`game/builds/` 等快取和輸出目錄。
- `art/concepts/sakuracho-moodboard.webp`：只有概念 moodboard，不是遊戲內正式背景或 sprite sheet。
- 目前沒有正式主角 Sprite、動畫、可玩房間、玩家控制、敵人、戰鬥或 Boss 實作。不能宣稱這些已存在。

---

## 3. 當前 CI 故障與修復方向

最近確認的已知 workflow run：
- Workflow：`Godot Windows Test Build`
- Run ID：`51022171240`
- 狀態：`completed / failure`
- 連結：https://github.com/kyle20130422-hash/Kurogane/actions/runs/51022171240

檢查當前 workflow 檔可見，它把 Godot 路徑設為：

```powershell
$godot = Join-Path $env:USERPROFILE "godot/Godot_v4.8-stable_win64.exe"
```

但後續用這個 GUI 執行檔跑 `--headless`。此前 CI 日誌曾只列出 Godot 4.8 版本 banner，PowerShell 得到空白 exit code，Import and parse project 步驟失敗。曾觀察到 setup action cache restore 後 console 執行檔不一定存在；不要假設 cache 一定包含 console exe。

### 修復要求
1. 安裝 Godot 4.8 Standard 和對應 export templates。
2. 明確確認 console executable 存在。若 setup action 的 cache 缺少 console 版本，從 Godot 官方 4.8 stable Windows build archive 重新下載並解壓，或使用其他可靠方式確保 console binary 可用。
3. 用 `Godot_v4.8-stable_win64_console.exe` 執行 headless 指令，不用 GUI exe 假裝 headless。
4. PowerShell 必須捕捉並輸出真正的 exit code 和 stdout/stderr，例如：
   ```powershell
   $output = & $godot --headless --path game --editor --quit 2>&1
   $exitCode = $LASTEXITCODE
   $output | ForEach-Object { Write-Host $_ }
   if ($exitCode -ne 0) {
       throw "Godot import failed with exit code $exitCode"
   }
   ```
5. 分開驗證：
   - 匯入／解析：`--headless --path game --editor --quit`
   - 主場景 smoke test：`--headless --path game --quit-after 3`
   - Windows 匯出：`--headless --path game --export-release "Windows Desktop" "builds/windows/Kurogane.exe"`
6. 確認 Export Templates 的版本與路徑，確認 `Windows Desktop` preset 的平台名稱、選項和架構正確。
7. 因為 `--path game` 指定專案目錄，export 輸出 `builds/windows/Kurogane.exe` 應落在 `game/builds/windows/Kurogane.exe`。workflow 的檢查路徑必須前後一致。
8. 確認 exe、pck 實際存在後才上傳 artifact。若有使用外置 PCK，就兩者都檢查；若調整為 embed PCK，則同步調整驗收規則，不要留下矛盾設定。
9. 日誌不要只印版本 banner；失敗時保留有用輸出並讓 workflow 真正 fail。
10. 修正後觀察新 run 的最終狀態、各 step 與 log。只有成功 run 才能標記 CI 已修復。

已知官方下載 archive 的歷史路徑曾使用：
`https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip`
執行前請確認 URL 仍有效，且 zip 內容包含 console executable。不要硬編未驗證的安裝路徑。

---

## 4. 世界觀核心（不可擅自改寫）

### 核心概念
一名戴斗笠、白面具的流浪武士，穿越神明、惡鬼、人類與混沌交錯的東亞黑暗奇幻世界，淨化被混沌侵蝕的存在，最後讓世界恢復原有的混亂平衡。

### 神明、惡鬼、人類、混沌
- **神明**：重視法則、秩序、階級與儀式；內部有守護者、改革者、強硬派與官僚。不能全寫成善，也不能全寫成暴君。
- **惡鬼**：重視力量、領地、家族、契約與自由；有掠奪者，也有守護族人的首領、工匠與商隊。不能只當怪物。
- **人類**：神鬼戰爭中承受最多傷亡，但不是統一陣營；有人依附神明、有人與惡鬼交易、有人中立，也有人出賣同族。
- **混沌**：有自主意識、會觀察與布局的純粹惡。不是神、鬼或普通疾病，不能感化或淨化，也沒有可被合理化的善意。它利用宿主原本的信念，將正義扭成絕對統治、將自由扭成弱肉強食、將安全渴望扭成監禁與盲從。

混沌感染四階段：
1. 耳語：宿主大致正常，環境有少量不自然黑痕。
2. 偏念：放大原本執念，極端行為被宿主視為合理。
3. 奪權：混沌控制部分行動和力量，宿主偶爾反抗。
4. 覆身：混沌掌握大部分身體，刻意保留宿主表情、聲音與招式欺騙對手。

**淨化不等於和解。** 玩家斬開宿主身上的混沌附著，讓神明或惡鬼恢復本心；他們仍保留記憶和立場，不一定喜歡玩家，也不會因此與敵對陣營和解。混沌本身只能被消滅、封存或切斷連接。

### 結局固定基準
閻羅王是最後 Boss。淨化閻羅王後，他協助封存混沌核心。神明和惡鬼恢復原本立場，舊有衝突重新開始；人類仍需在雙方之間生存，但混沌不再操縱世界。**不是大團圓、不是永久和平、不是所有陣營互相原諒。** 支線可以改變旁白和 NPC 去向，但不可推翻主線結局基準。

### 主角外觀鎖定
主角是人類流浪武士，姓名、身世和面具下身分暫時保留，不要擅自定案。
- 寬邊草斗笠。
- 純白、無表情的橢圓面具。
- 深藍色和服上衣、紅色衣襟／滾邊。
- 破舊褐色披巾／旅行披布，會隨動作飄動。
- 黑色寬鬆袴褲。
- 小腿綁帶、簡單草鞋。
- 單把武士刀與腰間小布袋。
- 輕裝旅行者體型。**不可增加厚重盔甲、骷髏鬼面、雙刀或改變主剪影。**

美術方向是原創手繪 2D 東亞黑暗奇幻，墨線、空氣透視、克制配色、環境敘事。Hollow Knight、Nine Sols 只是類型與氛圍參考，不得複製角色、地圖、UI、名稱或具辨識度的美術。

---

## 5. 世界區域與探索拓樸

九個主要區域：
1. 輝夜之庭：月影竹林、庭園、古宮。
2. 落櫻鎮：人類起始聚落、祭典、回訪樞紐。
3. 雲津古都：人類舊都、文庫、河港。
4. 八岐淵：八條水脈、沼澤、瀑布、深潭。
5. 斷戈荒原：神鬼古戰場、地下軍道。
6. 鬼燼熔谷：惡鬼鍛造城、礦坑、熔流。
7. 天衡京：神明都城、官署、天階。
8. 封印之地：古代封界與四方鎮柱。
9. 混沌源海／冥府十殿：混沌核心與閻羅殿。

世界是可回訪的房間式連通地圖，不是九個互不相干的線性關卡。各區有上下層、地下路線、捷徑和能力門檻。房間 ID 是穩定開發識別碼，不是畫面顯示名稱。依 `WORLD_ATLAS.md` 使用既有 ID，區域改名不可隨意改 ID。

### 落櫻鎮第一段房間
- SK-01 枯橋入口：起始畫面、斷橋、簡單敵人教學。
- SK-02 櫻石坡：低平台與短斷崖，教跳躍與落地。
- SK-03 南町門：聚落入口、第一個息燈存檔點。
- SK-04 櫻街：居民、商店、NPC、回訪樞紐。
- SK-05 祭禮巷：紙燈、鼓架、攤棚，Boss 前置區。
- SK-06 百戲祭場：龍獅雙瑞 Boss 戰場。

初期切片先做能玩的短路線，不需要一次把所有房間都完成；但資料 ID 和連接必須依世界地圖文件。

---

## 6. Boss 與敵人方向

Boss 預定名單：
- 落櫻鎮：龍獅雙瑞（舞龍／舞獅祭典祥瑞形象）。
- 輝夜之庭：天狗。
- 雲津古都：橋姬。
- 斷戈荒原：刑天。
- 鬼燼熔谷：酒吞童子。
- 八岐淵：八岐大蛇。
- 天衡京：風雷雙將。
- 高難度挑戰：佛祖法相（被混沌侵蝕的架空法相投影，不把現實歷史佛陀定義為邪惡）。
- 最終 Boss：閻羅王（全遊戲最後一場 Boss，不再追加終局 Boss）。

### 首 Boss：龍獅雙瑞
使用現實東方舞龍舞獅意象即可，不要硬塞複雜身世或古老最強神獸設定。這是祭典守護祥瑞意象被混沌附著後開始攻擊人。難度 I，作為玩家第一個 Boss 教學：
- 獅舞：近距離跳撲、短衝、落地震動。
- 龍舞：長距離身軀掃擊、低空掠過、高低蛇行。
- 雙瑞合舞：兩者短時間同場攻擊，但不能無預警封死所有安全位置。
Boss 房為寬闊圓形廣場、兩側矮看台與鼓架、平整中央地面，不用大量平台跳躍增加難度。淨化後祭場恢復安靜、鎮民重新點亮紙燈；龍獅不是玩家寵物或永久盟友。

### Boss 公平性
每招要有清楚前搖、方向、落點或範圍訊號；玩家可選閃避或彈刀，不能用沒有提示的隨機攻擊製造難度。大型 Boss 需有可理解的安全空間與反擊窗口。

---

## 7. 十個小型勢力

這些是原創小群體，不要照搬其他遊戲的小勢力，也不要將整個物種等同善惡或陣營：
1. **燼芽巢群**：鬼燼熔谷火靈，維護巢孔與熱源，不應只被當燃料。
2. **石脈蠕民**：地下以震動溝通的蠕形族群，能判讀石脈和水脈。
3. **竹節鈴童**：輝夜之庭竹林風靈，以風音交換路徑訊號。
4. **紙翅引燈隊**：落櫻鎮／雲津古都紙燈蛾靈，以夜路燈號引導旅人；第一切片優先呈現。
5. **逆潮舟社**：人類與河居異種組成的渡運組織，掌握水道、航簿和船運。
6. **蘆背藥棚**：八岐淵濕地採藥醫療共同體，反對過度採集。
7. **拾旗群**：荒原戰場遺民，收集兵器、辨認遺骸、保存無名死者。
8. **鐵契匠坊**：鬼燼熔谷混居工匠行會，以契約而非族籍組織。
9. **雲階拾聲者**：天衡京低階役靈與退役樂官，保存被刪除的鐘聲。
10. **白簿抄手**：冥府紙形小吏，保存亡者證詞，不負責裁決。

支線結果以具體世界狀態旗標記錄，不用單一好感度。完成後要有可見環境／服務／路線變化。不要把十個群體全部塞進第一章。第一切片只要讓玩家看見紙翅引燈隊。

---

## 8. 玩法規格（目標，不是現成程式）

核心為武士刀戰鬥和類銀河城探索：
- 戰鬥：三段刀擊、跳躍攻擊、閃避／衝刺、精準彈刀、治療。
- 探索能力：空中追加移動、貼牆攀附、水下通行、破障斬。
- 世界互動：息燈存檔、捷徑、地圖探索、NPC 對話、區域紀錄。
- 玩家移動、戰鬥、動畫、互動狀態應分離。
- Boss 攻擊由明確狀態／時序驅動。
- 房間資料使用穩定 Room ID；出口包含目標房間 ID、入口 ID 和可選解鎖條件。
- 存檔保存玩家進度與持續世界狀態，例如開啟的門、捷徑、Boss、機關和淨化宿主。
- 鍵盤與控制器共用 InputMap，之後可支援重新綁定。

建議先做可測的最小基礎：左右移動、跳躍、地面碰撞、鏡頭跟隨、生命值、基礎刀擊和單一練習敵人。之後再加入閃避、彈刀、三段連擊、治療與控制器。不要一次建立複雜但無法驗證的完整框架。

---

## 9. 美術資產製作與品質要求

使用者不會畫畫；原創角色、敵人、Boss、場景、Sprite 動畫、UI、特效與美術整合由開發代理負責。每個正式角色都需要一致的 Sprite 動畫集，不可拿單張概念圖冒充動畫。

主角動畫優先順序：
1. Idle。
2. Run／Walk。
3. Jump start、rise、fall、land。
4. 三段不同刀擊。
5. Dash／evade。
6. Parry 起手、成功接觸、恢復。
7. Hurt／knockback。
8. Heal。
9. Death／downed。
10. 特殊探索能力。

建議透明 PNG，起始 Sprite cell 可先試 256×256；保持固定腳底基線與 pivot，斗笠及披巾不可被裁切。

落櫻鎮環境以模組化素材組裝：遠景、背景剪影、可玩地形、獨立碰撞／通行幾何、近景裝飾、天候粒子與光照。先做木牆屋簷、石街、階梯、斷橋、平台、紙燈、布幔、鼓架、攤棚、櫻樹和落花。

格式：
- 角色／UI／特效：透明 PNG。
- 大型繪製背景：PNG 或 WebP source，實際遊戲檢查後決定匯入壓縮。
- 音樂：OGG Vorbis。
- 音效 source：WAV。
- 字型僅使用允許商業再散布的授權。

目前唯一登記素材 `art/concepts/sakuracho-moodboard.webp` 為 Concept only。Steam AI 內容揭露只針對實際出現在出貨遊戲中的 AI 預生成素材；需保留來源紀錄。不可把 moodboard 放進宣傳截圖冒充真實遊戲畫面。

---

## 10. 開發路線圖與驗收方式

建議實際順序：

### Milestone A — 自動建置可信
- 修復 Godot 4.8 Console headless CI。
- 專案能匯入／解析。
- main scene 能啟動並在 headless 結束。
- Windows Desktop preset 能產生 exe／pck。
- artifact 有效且可下載。

### Milestone B — 第一個可玩房間
- 建立 Player scene/script。
- 左右移動、跳躍、重力、地面碰撞、鏡頭。
- 以 SK-01 枯橋入口作為第一個測試房間；簡單地形與掉落邊界。
- 加入生命值和最基本的傷害回饋。
- 至少一個可測試的簡單敵人或訓練目標。
- Windows build 可啟動並能用鍵盤操作。

### Milestone C — 基礎武士刀戰鬥
- 普通攻擊、可辨識的攻擊 hitbox 與受擊判定。
- 最小攻擊連段和冷卻／恢復。
- 閃避和彈刀的基礎版本；先確保判定公平。
- 適當的 UI／音效提示。

### Milestone D — 落櫻鎮短路線
- 依 `WORLD_ATLAS.md` 建立 SK-01 至 SK-05 的房間連接。
- SK-03 息燈作為存檔點。
- NPC 與紙翅引燈隊初次出現。
- SK-05 接往 SK-06。

### Milestone E — 龍獅雙瑞 Boss 垂直切片
- 完成龍舞和獅舞的可讀動作、命中與恢復窗口。
- 完成簡單但有辨識度的 Boss 場景。
- 淨化後的祭場燈火／環境狀態改變。
- 第一段遊戲可從開始走到 Boss 戰再返回聚落。

### Milestone F — 存檔、內容與擴展
- 穩定存檔、載入、重生與跨房間狀態。
- 加入其他區域、敵人、小勢力和 Boss。
- 加入控制器、選項、語言本地化、無障礙功能。
- 最後才進行 Steamworks、Steam Cloud、商店頁與正式 depot。

每個 milestone 需要有：變更摘要、實際執行的驗證命令、成功／失敗狀態、未解決問題、Windows artifact（若 build 成功）。若只有語法檢視而沒有執行 Godot，必須說明未經執行驗證。

---

## 11. Steam 最終目標

Steam 是成品發行平台，不是目前開發起點。最後成品必須有完整主線、Boss、探索地圖、存檔、鍵盤／控制器、設定、本地化、字幕／無障礙選項、音樂音效、Credits 和正式美術。先做獨立可執行遊戲，再接 Steam features：
- 成就。
- Steam Cloud（可先評估 Steam Auto-Cloud）。
- Steam Input 與控制器提示。
- Overlay pause／focus 行為。

未在實際裝置測試前，不要承諾 macOS、Linux 或 Steam Deck 支援。Steam 截圖必須來自真實遊戲 build，不能拿 moodboard 假冒。

---

## 12. 溝通規則與交付

使用者只希望掌握方向並實際測試；不想學程式、畫圖或操作 Godot。向使用者交付時：
- 使用繁體中文。
- 清楚區分「已寫入 GitHub」、「CI 已成功」、「已產出可下載 EXE」、「使用者實際遊玩通過」四種狀態。
- 只交付實際存在且確認成功的檔案與連結。
- 若工作量很大，先完成一個可靠的切片，不要用一堆空場景或文件充數。
- 不要每一小步都要求使用者批准；可逆且符合已定案方向的工作直接做。
- 使用者回報 bug 時，先重現、定位並修改根因，不要只改顯示文字或用 workaround 掩蓋。


---

## 13. 2026-12-22 — 最新遊戲程式實作狀態（此節優先於上方舊狀態摘要）

這一輪已把第一批可操作程式直接寫入 `game/`。Codex 接手時請先同步最新 `main`，不要把這些工作重新從零產生，也不要只將舊標題骨架拿來執行。

### 已寫入 GitHub 的程式與場景

**玩家**
- `game/scripts/player/player_controller.gd`
- `game/scripts/player/player_visual_placeholder.gd`
- `game/scenes/player/player.tscn`
- 功能：左右移動、地面／空中操控、跳躍、Coyote Time、Jump Buffer、短按跳躍控制跳高、地面閃避與冷卻、三段刀擊連段、受擊、生命值、短暫無敵、彈刀窗口、成功彈刀使 Boss 失衡、三格靈息治療、倒下後息燈重生。
- 玩家視覺目前由程式向量繪製；它只是臨時 silhouette，不是正式 Sprite 或逐格動畫。

**輸入**
- `game/scripts/systems/input_setup.gd`
- 於遊戲啟動時建立鍵盤、滑鼠和常見控制器預設，避免手動修改 InputMap。
- 鍵盤：A/D 或方向鍵移動、Space 跳躍、J／滑鼠左鍵攻擊、Shift 閃避、K／滑鼠右鍵彈刀、Q 治療、E 互動、R 重置、1–3 切換 Boss。
- 控制器：左類比移動、A 跳躍、X 攻擊、B 閃避、Y 彈刀、RB 治療、Start 互動。

**Boss**
- 通用系統：`game/scripts/bosses/boss_controller.gd`
- 暫代外觀：`game/scripts/bosses/boss_visual_placeholder.gd`
- 共用場景：`game/scenes/bosses/boss_encounter.tscn`
- 個別遭遇：`dragon_lion.tscn`、`tengu.tscn`、`hashihime.tscn`
- 龍獅雙瑞：獅舞躍撲、龍舞掃擊、半血後加入雙瑞合舞。
- 天狗：扇風遠距攻擊、俯衝，半血後加強風勢。
- 橋姬：長袖橫掃、橋下牽引、水鏡反流。
- Boss 攻擊使用預警／攻擊／恢復／失衡／敗北狀態，玩家可閃避或精準彈刀。

**測試場**
- `game/scripts/world/main.gd`
- `game/scripts/world/sakuracho_test_arena_art.gd`
- `game/scripts/world/rest_shrine_placeholder.gd`
- `game/scenes/main.tscn`
- `game/scenes/world/rest_shrine.tscn`
- `game/TEST_ARENA_GUIDE.md`
- `game/project.godot` 專案版本更新為 0.5.0，保留 1920×1080、16:9、Godot 4.8 Standard。
- 遊戲入口現在是開發用「戰鬥測試場」而不是正式劇情關卡，可用 1、2、3 切換三隻 Boss。
- 場景背景、主角、Boss 和息燈均為程式向量 placeholder，沒有生成或加入任何圖片。

### 必須清楚區分的狀態

- **程式已寫入 GitHub：是。**
- **在 Godot 4.8 完成匯入／解析：尚未確認。**
- **在 Godot 4.8 實際執行測試場：尚未確認。**
- **Windows EXE／PCK 成功匯出：尚未確認。**
- **正式 Sprite、角色動畫圖片、Boss 美術、音效：尚未製作。**
- **Steam 發行：仍是最終目標，並非已建立發行版。**

本環境沒有安裝 Godot 4.8 執行檔，因此不能在此聲稱 GDScript 已通過 Godot parser。Codex 的下一步是同步 main，使用 Godot 4.8 Standard 執行：
1. `--headless --path game --editor --quit`
2. `--headless --path game --quit-after 3`
3. 修正所有 parser、場景載入、型別和執行錯誤。
4. 修復既有 Windows CI 的 Console executable 問題，然後真的跑 Windows export。
5. 只有上述驗證成功後，才交付測試 build。

### Codex 實際驗收清單
- 玩家出生時腳底與地面相接，Boss 不會陷入地板。
- 相機能追蹤玩家，房間 16:9 顯示正常。
- 三隻 Boss 能使用數字鍵切換，生命條與名稱跟著更新。
- 玩家三段刀擊能傷害 Boss，單次揮刀不重複命中同一 Boss。
- Boss 前搖可辨識，地面閃避、跳躍或彈刀能避開／反制相應攻擊。
- 彈刀成功會中斷 Boss 並給予反擊窗口。
- 治療有施放時間，息燈可補滿生命與靈息，倒下後能重生。
- R 能在任何狀態下重置遭遇，包括玩家倒下後。
- 測試場只能被標記為開發原型，不可標記成正式 SK-01／SK-06 關卡。


### 13.1 追加修正（2026-12-22 同日後續提交）

- 主角 placeholder 現已依 gameplay state 做程式姿勢變化：待機呼吸、跑步擺腿、跳躍／下落姿勢、閃避低身、三段攻擊不同刀勢、彈刀架勢、治療動作、受擊顏色變化與披巾拖曳。
- `game/scenes/player/player.tscn` 的 Player collision mask 已加入 Boss layer（mask = 5），使玩家與一般地形和 Boss 都能發生物理碰撞。
- 這仍然不是 Sprite sheet 或真正逐格動畫。視覺呈現是 GDScript 向量繪圖，之後要以正式原創透明 Sprite sheet 取代，不應重寫 controller。
- 這些後續變更也尚未經 Godot 4.8 parser／執行器驗證。


### 13.2 玩家逐顆心格生命系統（2026-12-22）

已新增並接上測試場：
- `game/scripts/ui/heart_health_display.gd`：以程式繪製逐顆心格 UI，滿心為紅色、空心為暗色；不依賴圖片檔。
- `game/scripts/player/player_controller.gd`：玩家生命由 100 點改為預設 5 顆心；`maximum_health = 5`、`heal_amount = 1)。一般 Boss 攻擊扣 1 顆，重型招式扣 2 顆。
- `game/scripts/world/main.gd`、`game/scenes/main.tscn`：左上角 PlayerHealth 數值條已替換為 PlayerHearts；靈息數仍以文字顯示，Boss 血量仍使用數值條。
- `game/scripts/bosses/boss_controller.gd`：Boss 攻擊傷害改為以心格為單位；強力招式可扣 2 顆。
- `game/TEST_ARENA_GUIDE.md`、`game/README.md`：已記錄生命規則。

當前規則：初始 5 顆心；一般受擊扣 1 顆，重型攻擊扣 2 顆；三格靈息可各消耗一次，治療施放約 0.72 秒，每次補 1 顆心；息燈補滿生命和靈息。心格圖形是程式繪圖 UI，不是圖片 Sprite。

本次只確認檔案已寫入 GitHub。Godot 4.8 parser、執行和 Windows build 尚未通過實際驗證。Codex 必須確認心格 UI 顯示位置、滿／空狀態、受傷扣心、治療補心、死亡與息燈重置。


### 13.3 Area2D 戰鬥判定、混沌浪人與秘技系統（2026-12-22）

本次新增：
- 共用 Area2D Hitbox / Hurtbox，程式位於 game/scripts/combat。
- 玩家三段刀擊依各自有效時間啟動 Hitbox；Boss 與普通敵人也只在攻擊有效窗口啟動攻擊 Hitbox。單一 Hitbox 對每個 Hurtbox 只計算一次。
- 新增混沌浪人：巡邏、偵測、追擊、攻擊預警、拔刀斬、恢復、受擊硬直及敗北。
- 新增 SkillSystem：技能資料表、兩個秘技槽、解鎖／裝備 API、冷卻與共用靈息資源。
- 測試秘技：風切（F／控制器 LB，長距離水平風刃）、破雲斬（G／控制器右類比按下），各消耗 1 格靈息。
- 普通刀擊命中與成功彈刀可累積靈息；治療和秘技共用靈息；息燈和重生補滿。
- 測試場生成混沌浪人，保留 1／2／3 切換三隻 Boss 與 R 重置。
- game/COMBAT_AND_SKILLS.md 記錄技能方向、護符與探索能力後續安排。

這是第一輪程式提交，不能僅憑寫入 GitHub 就認定驗收成功。尚需 Godot 4.8 parser/import、主場景 smoke test、Windows export 與人眼遊玩驗收。正式 Sprite、技能特效、音效、技能裝備 UI、存檔進度與被動護符尚未完成。



### 13.4 落櫻鎮首段路線與持續存檔（2026-12-22）

本輪將正式遊戲入口由純戰鬥測試場切換為落櫻鎮首段可探索路線，並保留舊測試場。

**正式入口與除錯場**
- 正式入口仍是 `game/scenes/main.tscn`，現在使用 `game/scripts/world/route_controller.gd`。
- 舊的 Boss／敵人戰鬥測試場另存為 `game/scenes/testing/combat_test_arena.tscn`，仍使用原本的 `game/scripts/world/main.gd` 與測試場 UI。
- `game/project.godot` 版本更新為 0.7.0，新增 Autoload：`SaveGame`。

**已建立的房間**
- `SK-01 枯橋入口`：起始房間，配置第一隻混沌浪人作為普通敵人教學；擊敗後以世界旗標記錄。
- `SK-02 櫻石坡`：低矮平台與高低石階，串接 SK-01 和 SK-03。
- `SK-03 南町門`：聚落入口，放置第一個息燈。
- 房間連線依 `WORLD_ATLAS.md` 的既有 ID。SK-03 的 SK-04 後續出口尚未實作，不要將這三個房間描述為完整落櫻鎮。

**存檔**
- `game/scripts/systems/save_game.gd` 以 JSON 存在 `user://kurogane_save_01.json`，包含版本號、重生檢查點、世界旗標，以及技能解鎖／裝備資料。
- 新遊戲預設檢查點為 SK-01；抵達 SK-03 後與息燈互動（E）可補滿生命與靈息，保存 SK-03 重生位置。
- 死亡會回到最近保存的檢查點；若目前在不同房間，路線控制器先切回檢查點房間，再交由玩家死亡計時器完成重生。
- 混沌浪人被擊敗後會立即保存世界旗標，回到 SK-01 不再重生。
- `skill_system.gd` 已新增 `load_save_data`、`get_save_data`；呼叫 `unlock_skill` 或 `equip_skill` 會自動寫入技能進度。靈息數與技能冷卻不作為永久進度保存。

**仍未完成**
- SK-04 櫻街、NPC／紙翅引燈隊互動、SK-05 祭禮巷與 SK-06 百戲祭場。
- 存檔多槽／版本遷移／壞檔備份 UI；目前只有一個版本化 JSON 存檔檔。
- 正式 sprite、逐格動畫、背景插畫、音樂與音效仍未製作。本輪沒有生成圖片。
- 需要玩家實際遊玩確認房間切換、息燈、關閉後重開存檔及跨房間死亡重生。

**Godot 注意事項**
- Autoload 名稱是 `SaveGame`。任何呼叫必須保留這個專案名稱，不可誤寫成別的全域名稱。
- 以 Godot 4.8 Standard 執行匯入、main-scene smoke test、Windows x64 export；只有最新 run 成功才可交付 build。


### 13.5 主角待機與走路精靈圖（2026-12-23）

已新增第一張可拆格透明精靈圖：
- `game/assets/characters/protagonist_idle_walk_atlas.svg`：1024×512、4 欄 × 2 列、每格 256×256；上排四格 idle，下排四格 walk，角色朝右側身。
- 外觀依鎖定設計：寬邊草斗笠、純白無表情面具、深藍和服紅襟、破褐披巾、黑袴、綁腿、草鞋、單把收鞘武士刀與腰間小布袋。
- `game/scripts/player/player_sprite_animator.gd`：從 SVG AtlasTexture 建立 idle（4 FPS）與 walk（8 FPS）SpriteFrames。
- `game/scripts/player/player_visual_router.gd`：只在地面待機／走路時顯示新 Sprite；攻擊、彈刀、閃避、受擊、治療和空中狀態繼續顯示舊向量 fallback，避免破壞既有姿勢。
- `game/scenes/player/player.tscn` 已接入 SpriteAnimation 與 FallbackVisual。
- 本素材是首輪向量動畫 prototype，非最終批准美術；仍需檢查角色比例、腳底基線、步態節奏與遊戲實機觀感。


### 13.6 主角起跳、下落與落地動畫（2026-12-23）

- 將 \`protagonist_idle_walk_atlas.svg\` 擴充為 4 欄 × 5 列：待機、走路、跳躍／上升、下落、落地，每列各 4 格。
- \`player_sprite_animator.gd\` 現在建立 idle、walk、jump、fall、land 五個 SpriteFrames 動畫。
- \`player_visual_router.gd\` 依 \`is_on_floor()\` 與垂直速度切換空中動畫；由空中轉為接地時播放短暫落地動畫。
- 攻擊、彈刀、閃避、受擊、治療仍由既有 procedural fallback 顯示，不更改戰鬥程式或移動物理。
- 這是手工繪製的向量 prototype，尚非核准最終美術；CI 只驗證匯入、場景啟動與 Windows 匯出，人眼動作檢查仍待完成。
