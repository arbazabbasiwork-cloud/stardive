# Installing Stardive on iPhone from Windows (No Mac)

This fork copy adds two things so you can build and run Stardive from a Windows PC without owning a Mac:

1. **[.github/workflows/build-ipa.yml](.github/workflows/build-ipa.yml)** — Builds unsigned `.ipa` packages (`Stardive.ipa`, `iCTRLUITests-Runner.ipa`, and `iCTRL.ipa`) on GitHub's `macos-15-intel` cloud Mac runner (with Xcode 26.3).
2. **In-app API key settings in [App/ContentView.swift](App/ContentView.swift)** — Adds an **API Keys** button in the app so you can enter your OpenRouter (and optional Soniox) keys directly on the iPhone instead of pushing them over USB.

---

## Step 1 — Build the `.ipa` files on GitHub Actions

1. Create a GitHub repository (if you don't want to use private-repo macOS runner minutes, use a **public** repository — **do not put any API keys in the repository**, since keys are entered inside the app on your phone).
2. Upload/push all files from this folder (including `.github/workflows/build-ipa.yml`) to the `main` branch.
3. On GitHub, open **Actions → Build IPAs** (it runs automatically on push to `main`, or click **Run workflow**).
4. When the workflow finishes, download the **`stardive-ipas`** artifact `.zip` and extract it on Windows. It contains:
   - `Stardive.ipa`
   - `iCTRLUITests-Runner.ipa`
   - `iCTRL.ipa`

---

## Step 2 — Understand the Free Apple ID limits

With a free Apple ID (no paid Apple Developer account):
- **3 active sideloaded apps per iPhone** (enforced **per device**, so switching between multiple free Apple IDs does **not** give you more than 3 active apps at once).
- **7-day expiry** before apps must be re-signed.
- **10 App IDs per 7 days** per Apple ID (`Stardive` + its `StardiveWidgets` Dynamic Island extension uses 2 App IDs; `iCTRLUITests-Runner` uses 1 App ID).

Because **SideStore + iCTRL + iCTRLUITests-Runner + Stardive** would be **4 apps**, pick one of the two 3-app setups below:

### Option A (Recommended): SideStore + PC DDI Mount

Apps on iPhone (3 total): **SideStore** + **`iCTRLUITests-Runner.ipa`** + **`Stardive.ipa`**

- **Why this is best:** `vendor/iCTRL/README.md` specifically confirms that the **latest SideStore** signs the nested `PlugIns/iCTRLUITests.xctest` bundle inside `iCTRLUITests-Runner.ipa` (many signers skip `.xctest`, causing the runner to crash on launch), and SideStore refreshes all 3 apps wirelessly every 7 days.
- **Setup on Windows:**
  1. Install **iTunes** on Windows (for Apple Mobile Device USB drivers).
  2. Enable **Developer Mode** on your iPhone (`Settings → Privacy & Security → Developer Mode`, then reboot).
  3. Download **[iLoader](https://github.com/nab138/iLoader)** on Windows, connect your iPhone over USB, trust the PC, and install **SideStore** (iLoader also sets up SideStore's pairing file).
  4. On your iPhone, trust your Apple ID under `Settings → General → VPN & Device Management`.
  5. Install **LocalDevVPN** from the iOS App Store and turn it on.
  6. Open **SideStore** → **My Apps → `+`**, and install **`iCTRLUITests-Runner.ipa`** and **`Stardive.ipa`** (keep extensions when prompted so the Dynamic Island Live Activity works).
  7. Install Python + [`pymobiledevice3`](https://github.com/doronz88/pymobiledevice3) on Windows (`pip install pymobiledevice3`) to mount the Developer Disk Image (DDI) over USB whenever your iPhone reboots:
     ```powershell
     pymobiledevice3 usbmux list
     pymobiledevice3 mounter auto-mount
     ```
     *(If iOS prompts or requires a tunnel on Windows, run `python -m pymobiledevice3 remote tunneld` in an Administrator PowerShell window first.)*

### Option B: Sideloadly + On-Device DDI Mount (no SideStore)

Apps on iPhone (3 total): **`Stardive.ipa`** + **`iCTRLUITests-Runner.ipa`** + **`iCTRL.ipa`** (or **StikDebug**)

- **Why use this:** You can re-mount the DDI directly on the iPhone after a reboot without plugging into Windows, at the cost of re-sideloading from Windows every 7 days.
- **Caveat:** If Sideloadly does not sign the nested `PlugIns/iCTRLUITests.xctest` inside `iCTRLUITests-Runner.ipa`, the runner will open and crash immediately—in that case, switch to **Option A (SideStore)**.
- **Setup:**
  1. Install **iTunes** and **Sideloadly** on Windows, then sideload `Stardive.ipa`, `iCTRLUITests-Runner.ipa`, and `iCTRL.ipa`.
  2. Trust your developer certificate in `Settings → General → VPN & Device Management`.
  3. Install **LocalDevVPN** from the App Store, generate a **RemotePairing** file on Windows (via **iLoader** or `idevice_pair`), share it to **iCTRL**, and follow **iCTRL → Settings → Runtime requirements → Mount without a Mac**.

---

## Step 3 — Launch and Configure on iPhone

1. **Start the runner:** Tap **iCTRLUITests-Runner** on your Home Screen (or **Start Server** in `iCTRL` if using Option B).
   - Enter your iPhone passcode if prompted.
   - Allow **Notifications** (required to approve pairing requests).
   - Allow **Local Network** if asked.
2. **Enter your API keys in Stardive:**
   - Open **Stardive** and tap **Set API Keys** (top-right).
   - Paste your **OpenRouter API key** (required) and **Soniox API key** (optional; leave blank to use Apple on-device speech recognition), then tap **Save**.
3. **Run a voice session:**
   - Tap **Talk** in Stardive and allow Microphone access.
   - Long-press the **Pairing Request** notification from the runner and tap **Allow**.
   - Leave Stardive (go to the Home Screen or another app) and speak your instruction.
   - *(If the Dynamic Island stays empty, turn on Live Activities under `Settings → Apps → Stardive`.)*
