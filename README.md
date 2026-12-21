# 安裝人事系統工具

只給**受邀的同仁**使用。需要 Windows 電腦、你的 GitHub 帳號，還有人事系統的帳號和密碼。

## 方法一：請 AI 裝

把下面這一段複製，貼給你的 AI：

```text
請在這台 Windows 電腦執行下面這一行，幫我安裝人事系統工具。執行後會跳出一個新視窗，請一步一步告訴我要按哪裡。
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/FD-Tool/install/main/install.ps1 | iex"
```

## 方法二：自己裝

1. 複製下面這一行（右邊有複製的按鈕）：

   ```powershell
   irm https://raw.githubusercontent.com/FD-Tool/install/main/install.ps1 | iex
   ```

2. 按一下鍵盤的 **Windows 鍵**，打 `powershell`，再按 **Enter** 鍵。會跳出一個視窗。
3. 按鍵盤的 **Ctrl** 和 **V** 貼上，再按 **Enter** 鍵。
4. 照視窗裡的中文字做。

看到「★ 裝好了！」就裝好了。之後回到你的 AI，用講的請它幫你做事，例如「用人事系統工具，幫我下載上個月的差勤月報」。檔案會放在「下載」資料夾裡的「人事系統檔案」。

## 說「還沒有受邀」

把畫面上的 GitHub 帳號名稱，傳給當初給你這個工具的人。他加好之後，再裝一次。

---

安裝程式的內容都在 [install.ps1](install.ps1)。工具本身是私人的，沒有受邀就下載不到。GitHub 的登入只用來下載，裝完就從電腦刪掉。
