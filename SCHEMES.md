## Xcode Project Configuration & Schemes

Managed by dev-standards. `copier update` replaces this file, so don't edit it here. Record app-specific differences (for example a separate watchOS target, or a platform deliberately left out) under "Exceptions to the standards" in `CLAUDE.md`.

This project follows modern Xcode best practices for managing multiple platforms, build configurations, and environments. 

### Schemes & Version Control
* **Shared Schemes:** All primary schemes are marked as **Shared** (`Product > Scheme > Manage Schemes`) and committed to version control. This ensures consistency across all development machines.
* **Environment-Based Schemes:** Schemes are divided by *environment* (`ZoneScope-Development`, `ZoneScope-Production`), not by build type. 
  * **Run/Test/Analyze** actions use the `Debug` configuration.
  * **Profile/Archive** actions use the `Release` configuration.
* **Configuration Files:** Build settings are abstracted into plain-text `.xcconfig` files rather than being hardcoded in the `.xcodeproj` file to prevent merge conflicts.

### Configuration Files (`Config/`)
The folder sits outside any file-system-synchronized group, so the files aren't bundled into the app.

| File | Owner | Set as | Contents |
|---|---|---|---|
| `Project-Debug.xcconfig` | dev-standards | Project base configuration, Debug | Debug settings; includes `Project-Shared` |
| `Project-Release.xcconfig` | dev-standards | Project base configuration, Release | Release settings; includes `Project-Shared` |
| `Project-Shared.xcconfig` | dev-standards | (included) | Signing, Swift language settings, warnings; includes `Project-App` last |
| `Project-App.xcconfig` | this app | (included) | Platforms, deployment targets, `MARKETING_VERSION`, `CURRENT_PROJECT_VERSION` |
| `<Target>.xcconfig` | this app | Target base configuration, Debug and Release | Bundle ID, Info.plist keys, entitlements, target-only settings |

* Keep every `buildSettings` block in `project.pbxproj` empty. If Xcode writes a value there after an edit in the Build Settings UI, move it into the right `.xcconfig` file.
* Version numbers are set once, in `Project-App.xcconfig`, so the app, its extensions, any watch app and test targets always agree.

### Multiplatform Targets
* **Single Multiplatform Target:** We use a consolidated multiplatform target (with `SUPPORTED_PLATFORMS` in `Project-App.xcconfig` listing every platform the app ships) rather than maintaining separate targets for iOS, iPadOS, and macOS.
* **Platform Filters:** Platform-specific files are managed using **Platform Filters** in *Build Phases > Compile Sources*, rather than wrapping entire files in `#if os()` conditional compilation blocks.

### Target Structure
* **`ZoneScope-Development` scheme:** Includes the main app, unit tests, UI tests, and any active extensions. "Parallelize Build" and "Find Implicit Dependencies" are enabled for fast feedback.
* **`ZoneScope-Production` scheme:** Streamlined strictly for archiving the final, optimized build for App Store distribution.
