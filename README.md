# STRAIN • The Bite
An early solo iPhone combat prototype. Original story and design by the project creator. UIKit + SceneKit (Objective-C++) with a portable C++17 simulation. No Unreal assets, accounts, audio, saves, multiplayer or network service. Temporary geometric figures and scenery. No App Store distribution assets. The controls and performance still need device testing.

## Walkthrough
Play in landscape. Drag the left circle upward. After the bite, tap Shoot for auto-aim at the closest enemy within 14 m, Strike up close, or Fire to spend 25 energy. Holster the pistol to enable the electric Arc against nearby groups. Dodge briefly prevents damage. Approach a fallen enemy within 3 m and tap Absorb. Two absorptions unlock one permanent choice for this run. Power adds 12 damage per hit. Armor reduces incoming damage by 45%. Defeat the larger Warden, then head to the gate. Retry resets the run.

## Build
Run bash build.sh on a Mac with Xcode and the iPhone SDK. It tests the C++ model, compiles an arm64 iOS app and packages build/Strain.ipa. The unsigned package requires compatible signing and provisioning before installation. Never commit signing materials. GitHub Actions builds, if enabled, use a macOS runner and upload a public unsigned artifact. The model alone can be tested on Linux or macOS with c++ -std=c++17 test.cpp -o /tmp/strain-test && /tmp/strain-test.

## Device checks
Verify landscape safe areas, simultaneous movement and attacks, arc range, both evolutions, retry and victory on iPhone 17. Move the combat model into Unreal only after validating the loop. SceneKit presentation is iOS-specific.
