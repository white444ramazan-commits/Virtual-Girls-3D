# Virtual Girls 3D

An Android-first 3D character and villa simulator prototype built with Godot 4.

## Current prototype

- Landscape-oriented 3D villa environment with basic collision.
- Playable fictional adult character built from placeholder 3D meshes.
- Third-person and first-person camera toggle.
- Tablet touch controls plus keyboard controls for desktop testing.
- Three placeholder outfit color sets.
- Simple greeting animation.
- Android ARM64 APK export through GitHub Actions.

## Build

Open this folder in Godot 4.4.1 or later. Use the Android export preset for Android. The GitHub Actions workflow runs on pushes to the main branch and can also be started manually from the Actions tab.

The APK is uploaded as the VirtualGirls3D-Android-APK workflow artifact.

## Roadmap

1. Replace placeholder character geometry with licensed, high-quality adult character assets.
2. Add detailed face/body customization and separate clothing meshes.
3. Improve villa materials, lighting, interiors, and interactions.
4. Add character save slots and optional online features.

All characters are fictional adults. Clothing changes are a customization feature; the project does not include explicit sexual content.


## Android build pipeline

The repository builds a debug ARM64 APK with GitHub Actions using the official Godot 4.4.1 Android export templates.
