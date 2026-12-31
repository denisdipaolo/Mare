# 🌊 Mare

A native SwiftUI meditation timer for iPhone, iOS 17 or newer. No account, external dependencies or network service. The included audio files are the selected bowls.

## Using Mare

- Tap the ring for 20 seconds of silent preparation. The outer line contracts until the opening strike. Your full selected time begins then. Check your media volume first. The bells use media playback and can sound in silent mode.
- Swipe vertically on the ring or hold it briefly to change duration. Tap a neighboring number or scroll, then tap done or the ring. Mare starts at 15 minutes and remembers the last selection in five-minute steps from 5 through 60.
- While meditating, hold the ring to pause. Resume or end early. Only sessions that reach their closing bell count.
- Tap the chevron or swipe up from outside the ring for practice history. Swipe down or tap the chevron to return.
- Meditation uses a black background and light blue ring. After 30 seconds of inactivity Mare dims further on any screen. Tap once to wake it. The closing bell restores the white screen. The screen stays awake during meditation. You can manually lock it. Keep Mare running until the closing strike. Force-quitting interrupts playback.
- A soft impact marks starting and entering duration selection. Each duration change has a selection tick. There are no scheduled vibrations during meditation. Reduce Motion replaces expansion with a faint stationary pulse.

## Practice

Completed session start times are kept in UserDefaults on device. Calendar days and the hourly distribution use the device's current time zone. Multiple sessions on one day count once toward total days and streaks, and individually in the distribution. A streak ending yesterday remains current until the end of today. Uninstalling the app can remove history.

## Running

Open Mare.xcodeproj in Xcode. Select the Mare scheme, choose an iPhone simulator and press Run. For a personal iPhone, select the Mare target, choose your team under Signing & Capabilities, and change the bundle identifier if needed. Connect and select the iPhone, then press Run. Follow any device prompts about trust and Developer Mode.

For a hardware check, start a 10-minute session and lock the phone. Listen for the opening bowl, one lighter bell at minute five and one deep strike at minute ten. Check that the session counted once. Test pause and resume, volume, interruptions, and the feel of the selection haptics on the phone.

## Development

From this directory run the following to verify the generated PCM tracks and local calendar calculations.

    swiftc Mare/Practice.swift Tests/main.swift -o /tmp/mare-tests && /tmp/mare-tests

Debug launch arguments -selector, -history and -session open the corresponding states. The audio track uses a temporary sparse WAV file between strikes. No alarm is scheduled outside the app.
