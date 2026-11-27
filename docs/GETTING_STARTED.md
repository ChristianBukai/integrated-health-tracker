# Getting started — what to do and how

This guide takes you from "documents are approved" to "the first build of the app is on my iPhone". Everything here is **free**.

The big picture, following the teacher's workflow:

| Step | Who | Status |
|---|---|---|
| 1. Write and approve the spec | You | ✅ Done (`SPEC.md` v1.0) |
| 2. Agent drafts the design | Claude | ✅ Done |
| 3. Approve the design | You | ✅ Done (`DESIGN.md` v1.0) |
| 4. Agent implements, one step at a time | Claude, via `/implement` | ⏳ Next, after the setup below |
| 5. Check the result against the acceptance criteria | You | after each step |

---

## Part A — Push the latest commits to GitHub

Claude can't push for you because it doesn't have your GitHub login. GitHub Desktop does.

1. Open **GitHub Desktop**.
2. Top left, make sure **Current repository** is `integrated-health-tracker`.
3. Click **Push origin** in the top bar. If it says **Fetch origin** instead, click that first, then **Push origin**.
4. Check on github.com: the repository should show the latest commit message.

You'll do this after every `/implement` step too.

---

## Part B — Install Git for Windows (about 5 minutes)

*Why:* the AI helpers run `git` commands to see what changed. Right now `git` only exists inside GitHub Desktop.

1. Go to **git-scm.com** → *Download for Windows* and run the installer.
2. Keep the default options; just click **Next** through the screens.
3. Open a **new** PowerShell window and type:
   ```powershell
   git --version
   ```
   You should see something like `git version 2.x`. If you see "not recognized", restart the PC and try again.

---

## Part C — Install Flutter (about 20 minutes)

*Why:* Flutter is the free toolkit the app is written in. Claude needs it on your PC to run the automated tests.

1. Go to **docs.flutter.dev** → *Get started* → *Install* → **Windows**, choose **iOS** as the target if asked, and follow the **manual install (download zip)** route.
2. Download the Flutter SDK **zip** (stable channel).
3. Extract it to **`C:\src\flutter`**. Create the `C:\src` folder first. Don't use `C:\Program Files`; Flutter needs a folder without special permissions.
4. Add Flutter to your PATH, so Windows can find the `flutter` command:
   1. Press the Windows key and type **"Edit environment variables for your account"**, then open it.
   2. Under *User variables*, select **Path** → **Edit…** → **New**.
   3. Type `C:\src\flutter\bin` → **OK** → **OK**.
5. Open a **new** PowerShell window and run:
   ```powershell
   flutter --version
   flutter doctor
   ```

**Reading `flutter doctor`:** it lists ✓ and ✗ items. For this project:

| Line | Do you need it? |
|---|---|
| Flutter | ✓ **Yes**, must be ticked |
| Windows version | Fine either way |
| Android toolchain | ✗ is **OK**: we don't build for Android |
| Chrome | Optional (handy for previewing screens) |
| Visual Studio | ✗ is **OK** for now |
| Xcode | Won't appear on Windows. That's expected; iOS builds happen in the cloud (Part F). |

---

## Part D — Create a separate Apple ID for signing (about 10 minutes)

*Why:* to install your own app on your iPhone without paying Apple, a free tool "signs" it with an Apple ID. That tool is third-party software, so **don't give it your main Apple ID**.

1. Go to **account.apple.com** (or appleid.apple.com) → **Create Your Apple Account**.
2. Use an email address that isn't linked to your main Apple ID.
3. Turn on two-factor authentication when asked.
4. Write the login down somewhere safe. **Never** put it in the repository or paste it to an AI.

You don't need to sign in to this Apple ID on your iPhone. It's only used by the signing tool on the PC.

---

## Part E — Run the first implementation step

1. Make sure everything is committed and pushed (Part A). The pipeline refuses to start with uncommitted changes.
2. Open Claude Code in this project. A new session is safest, so it loads the new `/implement` command.
3. Type:
   ```
   /implement DESIGN.md 1
   ```
4. What happens next, automatically:
   1. The **orchestrator** checks that the design document is complete.
   2. The **implementer** creates the Flutter project in `app/` and the cloud-build workflow, then runs the tests.
   3. A fresh **verifier** re-runs the tests and checks the changes against `DESIGN.md`. It never fixes anything itself.
   4. If something fails, it goes back to the implementer (a limited number of times).
   5. You get a summary: what changed, the verifier's verdict, and anything **you** need to do.
5. Read the summary. If you're happy, commit (Claude can do this) and **push** in GitHub Desktop.

---

## Part F — Get the app onto your iPhone (after step 1)

### F1. Download the build from GitHub

1. On github.com, open the repository → **Actions** tab.
2. Click the newest run of the iOS build workflow. Wait for the green tick; a build takes several minutes.
3. Scroll down to **Artifacts** and download the file. It's a `.zip` containing an `.ipa`, the iPhone app file. Unzip it.

The free plan includes a limited number of cloud-Mac minutes per month (roughly 10–20 builds). Only build for the phone when you actually want to test on it.

### F2. Install it with a sideloading tool

1. Install a free sideloading tool for Windows, for example **Sideloadly** (sideloadly.io). Follow its install instructions. They may tell you to install Apple's own iTunes / Apple Devices software first.
2. Connect the iPhone to the PC with a USB cable. On the phone, tap **Trust This Computer**.
3. In Sideloadly, drag in the `.ipa`, enter the **separate Apple ID** from Part D, and press **Start**. Type the password yourself.
4. On the iPhone:
   1. Go to **Settings → General → VPN & Device Management**, tap the developer entry and choose **Trust**.
   2. Go to **Settings → Privacy & Security → Developer Mode**, turn it on and restart the phone when asked. This option only appears after a self-signed app has been installed.
5. Open the app. If it starts, SPIKE-02's basic test passed 🎉

### F3. Every 7 days

Apps signed with a free Apple ID stop opening after 7 days. Reconnect the phone and sign and install the same `.ipa` again in Sideloadly. Your data in the app should survive this; we'll test that in step 3. Set a weekly reminder.

---

## Part G — The loop from then on

For each step in `DESIGN.md` §18:

1. Run `/implement DESIGN.md <step>`.
2. Read the summary and do any manual steps it lists (usually: install the new build on the phone and try it).
3. Check the result against the acceptance criteria of that step's stories in `EPICS_AND_USER_STORIES.md`.
4. Commit and push.

Step 2 is the important one: it tests whether the app can read your Dexcom glucose from Apple Health. Write down what you see on the phone. The result decides whether glucose stays in the MVP.

## If you get stuck

Tell Claude exactly what you did and paste the error message. Never paste passwords, your Apple ID or real health data.
