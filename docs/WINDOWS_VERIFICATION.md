# Windows 安裝驗證（2026-12-01）

本次新增 Windows 安裝、展示／真實網站啟動及 Docker Desktop 啟動腳本。原有模型服務仍使用 Windows CUDA；判題仍使用 Docker Linux 容器，不改為直接在主機執行使用者程式。

## 實際執行結果

- Windows PowerShell 5.1：所有根目錄 PowerShell 腳本語法解析通過；中文共用腳本成功載入、辨識 Python。腳本保存 UTF-8 BOM，Git 指定 CRLF checkout。
- 無既有模型、資料庫、虛擬環境的暫存乾淨副本：以 Python 3.12 執行 `setup-windows.ps1` 成功建立 `.venv`、安裝網站套件、完成遷移並匯入49題。
- 新環境實際安裝 Django 6.1.3；`start-windows.ps1 -Demo` 在 Windows PowerShell 5.1 成功啟動，`/login/` 與 `/assets/coach/app.css` 皆 HTTP 200。測試結束後停止此次建立的程序。
- 原 cpe-ai 環境240項測試通過；乾淨 `.venv` 環境另跑240項，全部通過。
- 前端 Enter／IME、獨立程式測試、清除對話、草稿與題目篩選檢查通過。
- `start-docker.ps1 -Build` 實際啟動 Docker Desktop、確認 Linux 引擎並建置 `cpe-judge:local` 成功。透過正式 `judge()` 呼叫編譯 C++，一般兩數差與 4294967296 大整數測資皆通過。
- 既有模型環境確認 PyTorch 2.11.0+cu128、Transformers 5.22.1、CUDA 可用。

## 驗證範圍

本輪沒有重新下載 Gemma 權重，也沒有在乾淨 `.venv` 重新安裝完整 CUDA 模型套件或重新執行模型推論。`-WithModel` 的安裝步驟沿用既有 CUDA 版本，並新增 NumPy 明確依賴與 CUDA 可用性檢查；真實教學品質的既有驗證見 `training/reports/guided-learning-review.md`。本輪未更動模型權重或教學策略。

硬體、驅動、Gemma 授權與 Docker Desktop 首次設定仍需使用者各自在自己的電腦完成。腳本不更改系統防火牆或全域執行原則；README 的 Bypass 僅限目前 PowerShell 視窗。
