# 喚名之森

把名字找回來的收集冒險 RPG。玩家在手繪的村莊與森林裡認識鈴獸、結伴、戰鬥，查出人們為什麼開始遺忘。

用 Godot 4.3 製作。這是完整版：序章、第一章到第九章、終章「一年後」與片尾名單，300 種鈴獸、28 張地圖、六則可以自由選擇要不要聽的「城鎮心事」。

各地路邊有會記住你的鐘，敲過的鐘之間可以互相傳送；雜貨攤也買得到「回村鈴」，在哪裡都能回風鈴村。收服的鈴獸會直接加入隊伍，隊伍滿 6 隻時就去牧場，從選單的「牧場」可以交換。

12 隻守護鈴獸各有一座守護舞台，跟著章節開放：先聽見傳聞，再接受試煉，通過以後才能丟球。選單的「守護鈴獸」可以看進度。

忘記的招式可以免費換回來：選單的「隊伍」點一隻鈴獸（在牧場的也可以），按「回想招式」。

城鎮裡敲敲門、跟路邊的鈴獸說說話，各章會有不同的反應。另外藏了六段小插曲；營火旁除了休息也可以聊天。

全破後在選單就能用「鐘聲之路」回到各地，把名冊補齊。

線上玩：https://unicornwall-chen.github.io/star-spirit-era/

## 怎麼玩

| 動作 | 手機 | 電腦 |
|---|---|---|
| 走路 | 按住畫面拖曳，或點地面 | 方向鍵、WASD，或點地面 |
| 說話、調查 | 右下角按鈕 | Enter、空白鍵、Z |
| 選單 | 右上角的書 | Esc 或 X |

想像 App 一樣開：iPhone 用 Safari 的「分享 → 加入主畫面」，Android 用 Chrome 的「選單 → 加到主畫面／安裝應用程式」。iPhone 主畫面版的進度與 Safari 分開存放，第一次打開時用存檔碼搬過去。

進度自動存在這台裝置。換手機時，到「選單 → 設定與存檔」複製存檔碼，再到新手機貼上。

## 用 Godot 打開

安裝 Godot 4.3（標準版），按「匯入」選這個資料夾的 `project.godot`，再按 F5。

| 想改什麼 | 去哪裡改 |
|---|---|
| 台詞 | `script/` 裡的劇本（寫法在 `0說明.txt`），改完執行 `python3 tools/script.py`，會產生 `data/story.json` |
| 地圖上人物、寶箱的位置 | `maps/` 的場景，拖動 `Spots` 裡的點 |
| 哪裡可以走 | 同一個場景的 `Walk`（藍，可走）與 `Block`（紅，障礙） |
| 草叢範圍、會遇到誰、等級 | `Grass`（綠）的形狀，還有地圖根節點右側的 `Monsters`、`Level Min`、`Level Max` |
| 出口 | `Exits`（黃） |
| 鈴獸能力、招式、相剋 | `data/data.json` |
| 新鈴獸的圖朝哪邊 | 原圖臉朝右的，把編號加進 `scripts/battle.gd` 的 `FACE_RIGHT` |
| 大頭照的臉朝哪邊 | 原圖臉朝右的人，把代號加進 `scripts/dialog.gd` 的 `FACE_R`，遊戲會自動翻面，讓兩個人面對面 |
| 鈴獸出招姿勢（已有 18 隻） | 放進 `art/atk/編號.webp`（臉朝左），出手的瞬間會換成這張，收招再換回來 |
| 村民側面站姿 | 放進 `art/npc/名字_side.webp`（臉朝左），說話時就會真的轉身 |
| 圖片 | `art/`，同檔名覆蓋就會換掉 |
| 之後章節才會用到的圖 | `art/next/`，已去背，匯出時不會包進遊戲 |
| 音樂、音效 | `audio/bgm`、`audio/se`，同檔名覆蓋就會換掉 |

## 程式

| 檔案 | 內容 |
|---|---|
| `scripts/g.gd` | 資料、存檔、傷害與經驗公式 |
| `scripts/main.gd` | 世界、相機、走路、標題、章末 |
| `scripts/battle.gd` | 戰鬥、捕捉、升級、學招式 |
| `scripts/splash.gd` | 片頭：WALLDY STUDIO 金線品牌動畫（配樂 `audio/bgm/j_walldy.ogg`），點一下可跳過 |
| `scripts/title.gd` | 標題畫面：動態背景、逐字登場的標題、選單。標題字與背景素材的產生程式在 `tools/title/` |
| `scripts/status.gd` | 狀態顯示：情報框旁的標籤、鈴獸身上的效果、成功時跳出的大字 |
| `scripts/mo.gd` | 戰鬥中的鈴獸：一張圖畫在網格上，蓄力、撲擊、後彈、殘影、拍翅膀都用程式彎曲身體做出來 |
| `scripts/fx.gd` | 招式演出：屬性決定顏色、形狀、聲音，種類決定動作。放進 `art/fx/招式代號.webp` 就會改用那一招的專屬圖 |
| `scripts/guard.gd` | 守護鈴獸的剪影、影子與舞台光圈 |
| `scripts/crest.gd` | 守護鈴獸的紋章（圖在 `art/crest/`，外圈會慢慢轉）與身上流過的光 |
| `scripts/panels.gd` | 選單、隊伍、名冊、背包、牧場、商店、設定 |
| `scripts/dialog.gd`、`hold.gd`、`evolve.gd`、`fader.gd` | 對話、呼喚名字、進化、轉場 |
| `scripts/story.gd` | 劇情順序與地圖上的人物 |
| `scripts/finale.gd`、`lights.gd`、`credits.gd` | 第九章、終章、城鎮心事、小插曲、村民、守護鈴獸；接光點；片尾名單（製作名單的文字在 `credits.gd`） |
| `web/music/` | 網頁版的配樂（mp3），瀏覽器在背景載入，不包進遊戲檔。循環點在 `data/loops.json`；換曲後把 `web/shell.html` 裡的 `.mp3?v=2` 加一號。`audio/bgm/` 是在 Godot 裡直接執行時用的同一批曲子 |
| `web/` | 網頁外殼、主畫面 App 圖示、傳連結的預覽圖。同檔名覆蓋圖示，再把 `shell.html` 裡的 `?v=2` 加一號就會換掉 |
| `scripts/map.gd`、`map_exit.gd`、`actor.gd` | 地圖、出口、人物 |
| `scripts/au.gd` | 音樂與音效播放 |
| `tools/bot.gd` | 自動試玩：`godot --path . --fixed-fps 60 -- --bot` |
| `tools/show.gd` | 開發用：直接開戰鬥、連拍指定招式 |
| `tools/script.py` | 把 `script/` 的劇本轉成遊戲用的 `data/story.json` |
| `tools/fonts.py` | 新增台詞用到罕見字時，重新縮字型 |
| `tools/music/` | 產生配樂與音效的程式 |

推送到 `main` 之後，GitHub 會自動試玩一小段，沒有錯誤才匯出並更新網站。

舊的網頁程式版在提交紀錄 `c27aebf`。

## 授權

- 字型：Noto Sans CJK TC、霞鶩文楷 TC、標題字底字 Kaisei Decol（皆為 SIL Open Font License 1.1）
- 配樂音色：FluidR3 GM 音色庫（MIT）
