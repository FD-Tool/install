# 人事系統工具（指令＋Skill＋參考資料）：一行安裝程式
#   irm https://raw.githubusercontent.com/FD-Tool/install/main/install.ps1 | iex
#
# 做的事：請使用者在瀏覽器登入 GitHub → 確認有受邀 → 下載私人 repo FD-Tool/nfa119hr-cli → 安裝 → 還沒設定帳號就請使用者設定 → 告訴他回到 AI 使用。
# 不需要系統管理員。GitHub 的登入只用這一次，下載完就從這台電腦刪掉，也不動電腦裡原本的 gh 登入。
# 這個檔案是公開的：不要放任何帳號、密碼、金鑰或個人資料。存檔用 UTF-8，不要加 BOM。

function Install-FDTool {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'      # Windows 內建的進度列會讓下載變很慢
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $repo = 'FD-Tool/nfa119hr-cli'
    $ref = if ($env:FDTOOL_REF) { $env:FDTOOL_REF } else { 'main' }      # 測試還沒合併的版本時用
    $line = 'irm https://raw.githubusercontent.com/FD-Tool/install/main/install.ps1 | iex'
    $ghVersion = '2.107.0'
    $ghHash = 'c3614688f33174151507c695fecdcf6cb66455106a6c6bcd765d6b1ef71c2135'      # gh_<版本>_windows_amd64.zip

    # AI 代理執行時沒有人能在這裡打字：另開一個視窗給使用者，這裡馬上結束。
    if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
        Start-Process powershell -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $line
        Write-Output 'OPENED: 已經另外打開一個視窗，安裝在那個視窗進行，這裡不用再執行一次。'
        Write-Output '給 AI：請告訴使用者「畫面上跳出一個新視窗，照裡面的中文字做」，然後等他說做好了。'
        Write-Output '完成後命令在 %LOCALAPPDATA%\nfa119hr\venv\Scripts\cli-anything-nfa119hr.exe，用 setup status 確認。'
        Write-Output '裝好之後由你直接用這個命令幫使用者做事；用法在 skill（cli-anything-nfa119hr）的 SKILL.md 和旁邊的 docs。'
        Write-Output '不要在對話裡問使用者的密碼或登入代碼。'
        return
    }

    $work = Join-Path $env:TEMP ('fdtool-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    $oldConfig = $env:GH_CONFIG_DIR; $oldPrompt = $env:GH_PROMPT_DISABLED
    $oldToken = $env:GH_TOKEN; $oldToken2 = $env:GITHUB_TOKEN
    $ok = $false
    try {
        Write-Host ''
        Write-Host '════════════════════════════════════════════'
        Write-Host '  安裝人事系統工具'
        Write-Host '════════════════════════════════════════════'
        Write-Host ''
        Write-Host '正在準備，請等一下，大約 1 分鐘…'
        New-Item -ItemType Directory -Force -Path $work | Out-Null

        $zip = Join-Path $work 'gh.zip'
        Invoke-WebRequest -UseBasicParsing -OutFile $zip -Uri "https://github.com/cli/cli/releases/download/v$ghVersion/gh_${ghVersion}_windows_amd64.zip"
        if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $ghHash) { throw '下載的檔案不完整' }
        Expand-Archive $zip (Join-Path $work 'gh')
        $gh = (Get-ChildItem (Join-Path $work 'gh') -Recurse -Filter 'gh.exe' | Select-Object -First 1).FullName

        # 獨立的設定資料夾：用完整個刪掉
        $env:GH_CONFIG_DIR = Join-Path $work 'login'
        $env:GH_PROMPT_DISABLED = '1'
        $env:GH_TOKEN = $null; $env:GITHUB_TOKEN = $null

        Write-Host ''
        Write-Host '★ 請做這 4 件事：'
        Write-Host '  1. 等一下會自動跳出一個網頁。網頁請你登入 GitHub 的話，先登入。'
        Write-Host '     （忘記密碼：按網頁上的 Forgot password 重設。也可以改用手機開 github.com/login/device 來做。）'
        Write-Host '  2. 看到一排空格子，點第一格，按鍵盤的 Ctrl 和 V（代碼已經幫你複製好了）。'
        Write-Host '  3. 按綠色的 Continue 按鈕。'
        Write-Host '  4. 再按綠色的 Authorize 按鈕（按鈕上的字是 Authorize 開頭）。然後回來看這個視窗。'
        Write-Host ''
        Write-Host '★ 請在 15 分鐘內做完。超過時間也沒關係，這個視窗會讓你再試一次。'
        Write-Host '（按 Ctrl 和 V 沒有反應的話，照著打下面這組像 ABCD-1234 的代碼。）'
        $logged = $false
        foreach ($try in 1..3) {
            Write-Host ''
            Start-Process 'https://github.com/login/device'
            & $gh auth login --hostname github.com --git-protocol https --web --clipboard --skip-ssh-key --insecure-storage
            if ($LASTEXITCODE -eq 0) { $logged = $true; break }
            if ($try -lt 3) {
                Write-Host ''
                Write-Host '✗ 這次沒有登入成功。不用擔心，什麼都沒有壞。'
                Write-Host '  常見原因：超過 15 分鐘，或最後沒有按綠色的 Authorize 按鈕。'
                Read-Host '★ 要再試一次，請按 Enter 鍵（會換一組新的代碼，網頁也會重新打開）' | Out-Null
            }
        }
        if (-not $logged) { throw '沒有登入 GitHub' }

        # 有寄給這個帳號、而且是這個 repo 的邀請，就直接接受，使用者不用去收信
        $env:FDTOOL_REPO = $repo
        $me = & $gh api user --jq .login
        $invite = & $gh api user/repository_invitations --jq '.[] | select(.repository.full_name == env.FDTOOL_REPO) | .id'
        foreach ($id in @($invite)) { if ($id) { & $gh api -X PATCH "user/repository_invitations/$id" --silent } }

        & $gh api "repos/$repo" --silent
        if ($LASTEXITCODE -ne 0) {
            Write-Host ''
            Write-Host '✗ 你的 GitHub 帳號還沒有受邀，所以不能下載。'
            Write-Host "★ 請把你的帳號名稱傳給當初給你這個工具的人： $me"
            Write-Host '  他加好之後，再重新安裝一次。'
            return
        }

        Write-Host ''
        Write-Host '登入成功。正在下載…'
        $zip = Join-Path $work 'app.zip'
        $headers = @{ Authorization = "Bearer $(& $gh auth token)"; 'User-Agent' = 'FDTool-install' }
        Invoke-WebRequest -UseBasicParsing -Headers $headers -OutFile $zip -Uri "https://api.github.com/repos/$repo/zipball/$ref"
        $headers = $null
        Remove-Item $env:GH_CONFIG_DIR -Recurse -Force           # 用不到登入了
        Expand-Archive $zip (Join-Path $work 'app')
        $script = Join-Path (Get-ChildItem (Join-Path $work 'app') -Directory | Select-Object -First 1).FullName 'scripts\start.ps1'
        if (-not (Test-Path $script)) { throw '下載的內容不完整' }

        powershell -NoProfile -ExecutionPolicy Bypass -File $script -InstallOnly
        if ($LASTEXITCODE -ne 0) { throw '安裝失敗，原因在上面' }
        $ok = $true
    }
    catch {
        Write-Host ''
        Write-Host '✗ 沒有裝好。'
        Write-Host '請照順序試：'
        Write-Host '  1. 看看這台電腦能不能上網。'
        Write-Host '  2. 把這個視窗關掉，再照一開始的方法貼一次下面這一行（已經幫你複製好了，按 Ctrl 和 V 就會出現）：'
        Write-Host "       $line"
        try { Set-Clipboard -Value $line } catch { }
        Write-Host '  3. 還是不行，把這個畫面拍照，傳給當初給你這個工具的人。'
        Write-Host "（原因：$($_.Exception.Message)）"
    }
    finally {
        $env:GH_CONFIG_DIR = $oldConfig; $env:GH_PROMPT_DISABLED = $oldPrompt
        $env:GH_TOKEN = $oldToken; $env:GITHUB_TOKEN = $oldToken2
        foreach ($n in 1..5) {      # 剛結束的程式可能還占著檔案，等一下再刪
            if (-not (Test-Path $work)) { break }
            Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
            if (Test-Path $work) { Start-Sleep -Seconds 1 }
        }
        if (-not $ok) { Read-Host '看完了，請按 Enter 鍵' | Out-Null }
    }
    if ($ok) {
        Write-Host ''
        # 裝好之後的事（設定帳號、告訴使用者接下來怎麼用）寫在工具自己的 start.ps1 裡，跟著版本走
        $after = Join-Path $env:LOCALAPPDATA 'nfa119hr\app\scripts\start.ps1'
        if (Select-String -Path $after -Pattern 'switch\]\$Welcome' -Quiet) {
            powershell -NoProfile -ExecutionPolicy Bypass -File $after -Welcome
            Read-Host '看完了，請按 Enter 鍵，關掉這個視窗' | Out-Null
        }
        else {      # 1.15.0 以前的版本：打開數字選單
            Write-Host '★ 裝好了！'
            & (Join-Path $env:LOCALAPPDATA 'nfa119hr\venv\Scripts\python.exe') -m nfa119hr.cli start
        }
    }
}

Install-FDTool
