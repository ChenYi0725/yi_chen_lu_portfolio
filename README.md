# Yi-Chen Lu — Lighting Design Portfolio

以 Flutter Web 製作的燈光設計師 Yi-Chen Lu 個人作品集，呈現劇場、歌劇、舞蹈及設計助理經歷，並提供個人介紹、履歷、工作文件與聯絡資訊。

作品與文字內容由 Google Sheets 發布的 CSV 讀取，圖片使用外部圖片網址。日常更新作品、簡介或履歷時，可直接維護試算表；程式與網站設定則在此儲存庫管理。

## 網站功能

- 首頁：作品照片自動輪播與作品集入口。
- Theatre、Opera、Dance、Assistant：作品列表，點擊後展開說明與圖片輪播。
- Paperwork：工作文件與外部連結。
- About、Contact：個人簡介與聯絡資訊。
- Resume：教育與工作經歷，以及履歷 PDF 連結。
- 響應式排版：一般螢幕每列三件作品，手機每列兩件。

## 技術與目錄

使用 Flutter／Dart、Provider、GoRouter、HTTP 與 CSV。主要使用情境為 Web，儲存庫也保留 Flutter 各平台的原生專案設定。

| 路徑 | 用途 |
| --- | --- |
| `lib/main.dart`、`lib/router.dart` | 應用程式入口與頁面路由 |
| `lib/page/` | 首頁、作品集、履歷等頁面 |
| `lib/component/` | 導覽列、作品相簿、圖片與履歷共用元件 |
| `lib/provider/` | 試算表讀取、資料狀態與響應式設定 |
| `lib/controller/` | 相簿展開與輪播控制 |
| `lib/model/` | 作品及履歷資料模型 |
| `lib/url.dart` | 各份 Google Sheets CSV 的公開網址 |
| `assets/font/` | 本地字型 |
| `web/` | Web 入口、圖示、SEO 與啟動設定的原始檔 |
| `test/` | Flutter 測試 |
| `build/web/` | 建置時產生的 Web 發布檔，不提交版本控制 |

## 本機開發

安裝 Flutter SDK；專案的 Dart SDK 條件為 `^3.8.1`。現有 GitHub Actions 使用 Flutter `3.32.2`。

```sh
flutter pub get
flutter run -d chrome
```

修改 `lib/` 或 `web/` 原始檔進行開發。`build/web/` 由編譯產生，請勿直接修改其中的 JavaScript 或 HTML。

執行圖片來源與輪播回歸測試：

```sh
flutter test
```

## 內容維護

在 Google Sheets 將對應工作表「發布到網路」，使用 CSV 格式的公開網址，並在 `lib/url.dart` 設定各頁的資料來源。網址中的 `gid` 決定讀取哪張工作表。

### 作品與文件

作品及 Paperwork 的第一列為欄位標題。程式依欄位位置讀取，請保持原有順序。

| 資料類型 | 必要欄位（依順序） | 選填欄位（接在後方） |
| --- | --- | --- |
| Theatre／Opera／Dance／Assistant | A 標題、B 說明、C 封面原圖、D 內頁原圖 | E 封面縮圖、F 內頁縮圖 |
| Paperwork | A 標題、B 封面原圖、C 外部連結 | D 封面縮圖 |

內頁原圖與內頁縮圖皆可在同一儲存格放入多個網址，以逗號分隔。縮圖順序須與原圖一致；缺少某張縮圖時保留空位置，例如 `thumb1,,thumb3`。

縮圖欄位可留空，網站會使用原圖來源並依用途設定 `width`。有獨立縮圖網址時優先使用縮圖來源；圖片服務須支援 `width` 參數，才會實際縮放圖片。

### 其他內容

- 首頁照片：每列第一欄為圖片網址，不放標題列。
- About／Contact：A 欄使用 `about`、`about_picture`、`contact` 作為識別，B 欄放對應文字或圖片網址。
- 履歷：資料來源分為教育、設計經歷、助理經歷與其他經歷，網址定義在 `lib/url.dart`。設計經歷依序讀取作品名、導演、場館、地點、連結與是否為外部網址；多位導演以分號分隔。
- 履歷 PDF：由獨立工作表的 B 欄讀取文件連結。

資料與圖片網址須能公開存取，網站訪客不需登入 Google 帳號。作品相簿資料有十分鐘的記憶體快取，更新試算表後，重新整理頁面可重新讀取。

## 圖片顯示

共用元件位於 `lib/component/photo/portfolio_image.dart`。Web 版使用原生 HTML `<img>`，其他平台則使用 Flutter 圖片元件。

- 首列與首頁當前圖片優先載入；其他圖片接近可視範圍約 240px 時才開始請求。
- 有縮圖時優先使用縮圖來源，展開作品後使用當前選取的原圖來源。所有 HTTP／HTTPS 圖片網址依用途自動設定 `width`：首頁 1920、作品封面 1200、內容大圖 1920、縮圖 400、About 1600；不限定圖片服務商。既有 `width` 會替換，其餘參數保留。
- 完全沒有圖片時顯示 `up coming`；只有封面時，展開後使用封面。縮圖失敗會嘗試原圖。
- 保留標題 hover 效果與點擊互動，支援瀏覽器原生的另存圖片、複製圖片及複製圖片網址選單。右鍵操作的是當下顯示的圖片，手機依瀏覽器支援使用長按。

Web 圖片不讀回 canvas，也不設定 `crossorigin`；一般跨來源圖片可直接顯示。Google Sheets CSV 本身仍須允許跨來源讀取。HTTPS 網站應使用 HTTPS 圖片；圖片主機的防盜連、登入限制或服務中斷仍會影響顯示。

## 建置與部署

```sh
flutter build web --release
```

輸出位置為 `build/web/`。網站使用沒有 `#` 的路由，部署主機需將 `/theatre`、`/about` 等頁面路徑回退至 Web 入口。

### Vercel

`vercel.json` 發布建置後的 `build/web/`，並設定靜態資源及頁面路由。`build/` 已從版本控制移除，因此部署流程必須先執行 `flutter build web --release`，再將產物交給 Vercel；僅推送原始碼不足以產生此目錄。現有 `vercel.json` 不會自行安裝 Flutter 或執行 Flutter 建置。

### GitHub Pages

`.github/workflows/flutter-web.yml` 在推送至 `main` 後安裝依賴、建置 Web，並將結果發布至 `gh-pages` 分支。請確認儲存庫的 Pages 來源及 Actions 推送權限已設定；若使用儲存庫子路徑網址，還需依部署路徑調整 base href 與路由回退方式。

## 版本控制

提交原始碼、字型、`pubspec.yaml`、`pubspec.lock`、測試、平台設定及部署設定。`build/` 由開發與部署流程重新產生，不提交版本控制。

其餘編譯產物、Dart 套件快取、測試截圖與暫存檔、IDE 個人設定、本機環境變數及 Vercel 本機 metadata 由 `.gitignore` 排除。
