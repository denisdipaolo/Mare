<h1 align="center">🌊 Mare</h1>

<p align="center">A quiet meditation timer for iPhone.</p>

<p align="center">
  <img src="docs/screenshots/timer.png" width="30%" alt="A blue ring set to 15 minutes on a white screen">
  &nbsp;
  <img src="docs/screenshots/settling.png" width="30%" alt="A thin outer ripple moving toward the blue ring on a black screen">
  &nbsp;
  <img src="docs/screenshots/duration.png" width="30%" alt="The vertical duration selector with 15 minutes between 10 and 20">
</p>

Tap the ring. You have **20 seconds** to settle in as the outer circle draws inward. A deep bowl opens the meditation. A lighter bell sounds every five minutes. One deep strike marks the end.

Mare starts at **15 minutes** and remembers your last choice. It works offline and keeps your practice history on your iPhone.

## Using Mare

- **Set the time** by sliding up or down on the ring. Choose 5 to 60 minutes in five-minute steps.
- **Pause** by holding the ring. You can also lock your phone and let the bells continue.
- **See your practice** by swiping up from below the ring. View your streak, total days and usual start times.

## Install on iPhone

You’ll need a Mac with [Xcode](https://developer.apple.com/xcode/), an Apple Account and an iPhone running iOS 17 or later.

1. [Download Mare](https://github.com/denisdipaolo/Mare/archive/refs/heads/main.zip), unzip it and open `Mare.xcodeproj`.
2. Connect your iPhone, unlock it and trust the Mac if prompted.
3. In **Xcode → Settings → Accounts**, sign in with your Apple Account.
4. Select the **Mare** project, then the **Mare** target. Under **Signing & Capabilities**, select your team and enter a unique bundle identifier such as `com.yourname.Mare`.
5. Choose your iPhone as the run destination and press **⌘R**. Follow any prompts to [enable Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).

With a [free Personal Team](https://developer.apple.com/support/compare-memberships/), run the project again every seven days to renew the installation.

**Just trying it out?** After step 1, choose an iPhone simulator in Xcode and press **⌘R**.

<details>
<summary>Developer notes</summary>

Mare uses SwiftUI and AVFoundation with no external dependencies. Run the audio and calendar checks from the project directory.

```sh
swiftc Mare/Practice.swift Tests/main.swift -o /tmp/mare-tests && /tmp/mare-tests
```

Debug launch arguments include `-selector`, `-history` and `-session`. To check background playback, start a ten-minute session and lock the phone. Listen for the opening bowl, a lighter bell at five minutes and one closing strike at ten.

</details>
