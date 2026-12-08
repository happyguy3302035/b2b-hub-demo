# 網站內容更新與維運操作手冊 (Website Operation & Handover Manual)

**適用專案：** B2B 高管訪談系列及白皮書推廣專頁（Executive Interview Series & Lead Gen Hub）  
**正式／演示網址：** `https://hub.primelayerai.uk/`  
**技術架構：** Astro + Tailwind CSS + Cloudflare Workers（Static Assets）  
**版本：** v1.0（2026年12月）  

---

## 一、 專案目錄結構一覽

所有日常內容、影片連結、講者資料及安全設定均集中於以下檔案，非技術人員亦只需修改純文字設定檔即可更新全站內容：

```text
b2b-exec-hub-demo/
├── public/                     # 靜態資源目錄（直接對應網站根路徑 /）
│   ├── favicon.png             # 網站分頁圖示
│   ├── og-image.jpg            # 社交媒體分享預覽圖（建議尺寸 1200×630 px）
│   ├── robots.txt              # 搜尋引擎爬蟲規則
│   └── sitemap.xml             # 網站地圖（SEO 索引）
├── src/
│   ├── data/                   # 【日常內容管理區】集數、YouTube 連結、講者資料
│   ├── components/             # 頁面模組（Hero、影片播放器、講者卡、白皮書 Modal）
│   ├── layouts/
│   │   └── Layout.astro        # 【全站設定區】SEO Meta 標籤、GTM / Pixel 追蹤碼
│   ├── pages/
│   │   └── index.astro         # 首頁主結構
│   └── index.js                # 【安全與邊緣路由】Cloudflare Worker 安全標頭（CSP/HSTS）
├── astro.config.mjs            # Astro 建置設定
└── wrangler.jsonc              # Cloudflare Workers 部署與資產綁定設定
```

---

## 二、 日常內容更新指南（無需改動網頁版面）

### 1. 新增或更換 YouTube 訪談影片
為確保所有觀看次數計入官方 YouTube 頻道，系統採用官方 YouTube Embed 模式。

1. 打開 `src/data/` 底下負責儲存集數資料的檔案。
2. 找到對應集數（Episode 1–4），或複製其中一段物件以新增第 5 集：
   * **`youtubeId`**：填入 YouTube 影片網址 `v=` 後方的 11 位英數代碼（例如 `https://www.youtube.com/watch?v=dQw4w9WgXcQ` 只需填入 `dQw4w9WgXcQ`）。
   * **`title`**：修改該集標題。
   * **`summary` / `takeaways`**：修改該集重點摘要。
   * **`whitepaperUrl` / `marketoFormId`**：對應的白皮書下載連結或 Marketo 表單 ID。
3. 儲存檔案並推送（Push）至 GitHub 主分支，Cloudflare 會自動重新建置並於約 1–2 分鐘內生效。

### 2. 更新講者及嘉賓資料（Speaker Profiles）
1. 將講者頭像（建議正方形 `400×400 px` 以上，JPG 或 WebP 格式）放入 `public/speakers/` 資料夾。
2. 打開 `src/data/` 底下的講者資料檔，更新以下欄位：
   * **`name`**：講者姓名
   * **`role` / `company`**：職銜及機構名稱
   * **`bio`**：講者背景簡介
   * **`avatar`**：對應圖片路徑（例如 `/speakers/speaker-1.jpg`）

### 3. 更新白皮書收集表格（Gated Lead Forms）
* **如採用方案 A（Marketo / CRM 官方嵌入碼）：**
  1. 打開白皮書彈窗組件（位於 `src/components/` 內之 Modal 組件）。
  2. 將客戶最新提供的 Marketo Form Embed Code 貼入指定容器內，無需修改外圍彈窗樣式。
* **如採用方案 B（獨立表單與名單匯出）：**
  1. 登入 Cloudflare Dashboard → 進入 **Workers & Pages → D1 SQL Database**（或透過專屬受保護匯出網址 `/api/export.csv`）下載最新 CSV 名單。
  2. 系統預設已啟用企業電郵驗證（自動阻擋 `@gmail.com`、`@yahoo.com`、`@hotmail.com` 等免費個人電郵）及香港《個人資料（私隱）條例》（PDPO）同意書必勾選驗證。

---

## 三、 網域、廣告追蹤碼與社交預覽設定

### 1. 替換 GTM / Google Ads / LinkedIn 追蹤碼
1. 打開 `src/layouts/Layout.astro`。
2. 在 `<head>` 區塊內尋找以下佔位符並替換為真實 ID：
   * **Google Tag Manager：** 將 `"GTM-XXXXXXX"` 替換為真實 GTM 容器 ID。
   * **Google Ads Conversion：** 將 `"AW-XXXXXXX"` 替換為真實轉化 ID。
   * **LinkedIn Insight Tag：** 將 LinkedIn Partner ID 替換為真實帳戶編號。
3. 如新增外部廣告追蹤腳本域名，請同步於 `src/index.js` 的 `Content-Security-Policy`（`script-src` / `img-src` / `connect-src`）內加入該域名，以免被瀏覽器安全策略阻擋。

### 2. 更換社交媒體分享預覽圖（Open Graph Image）
1. 製作一張 `1200×630 px` 的橫向推廣圖，命名為 `og-image.jpg` 並放入 `public/` 資料夾。
2. 於 `src/layouts/Layout.astro` 確認 `<meta property="og:image">` 及 `<meta name="twitter:image">` 指向 `https://你的正式域名/og-image.jpg`。
3. 上線或每次修改標題／預覽圖後，請前往以下兩個工具貼入正式網址並點擊 **Scrape again / Inspect** 清除社交平台快取：
   * **LinkedIn Post Inspector：** `https://www.linkedin.com/post-inspector/`
   * **Meta Sharing Debugger：** `https://developers.facebook.com/tools/debug/`

---

## 四、 上線部署與發布流程（Deployment Workflow）

本專案已連接 GitHub 與 Cloudflare Workers 自動化部署管線（CI/CD）：

1. **本地測試（可選）：**
   ```bash
   npm install
   npm run dev        # 啟動本地預覽（預設 http://localhost:4321）
   npm run build      # 產生正式靜態輸出至 ./dist
   ```
2. **正式發布：**
   * 將修改 Commit 並 Push 至 GitHub `main` 分支（或手動執行 `npx wrangler deploy`）。
   * Cloudflare 會自動執行 `npm run build` 並透過 `wrangler.jsonc`（`"run_worker_first": true`）將最新靜態資源與 `src/index.js` 安全邊緣層同步部署至全球 CDN 節點。

---

## 五、 系統安全配置與日常檢查清單（Security & Maintenance）

本網站於邊緣節點（`src/index.js`）強制執行以下企業級安全標頭，確保通過企業防火牆及安全審計：

* **`Strict-Transport-Security`**：強制全站使用 HTTPS（有效期 1 年，含 `includeSubDomains` 及 `preload`）。
* **`X-Content-Type-Options`**：設為 `nosniff`，防止 MIME 類型嗅探攻擊。
* **`X-Frame-Options`**：設為 `SAMEORIGIN`，防止網頁被惡意第三方網站嵌入（Clickjacking）。
* **`Referrer-Policy`**：設為 `strict-origin-when-cross-origin`，保護訪客來源私隱。
* **`Content-Security-Policy`**：嚴格限制腳本、字體、圖片及 `iframe`（僅放行官方 YouTube 播放器與授權廣告追蹤域名）。

### 定期維護建議（每月／每次大改版後）
1. 確認網頁內所有 YouTube 影片能正常載入及播放。
2. 提交一筆測試表單（使用公司電郵），確認 GTM / LinkedIn 轉化事件正常觸發且名單成功寫入。
3. 如更換主域名，記得同步更新 `src/layouts/Layout.astro` 內的 `canonical`、`og:url` 及 `public/sitemap.xml` 內的網址。