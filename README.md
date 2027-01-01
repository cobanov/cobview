# CobView

CobView, formerly Orbit, is a local 3D model viewer for the web, Android, iPhone, iPad, Mac and Windows.
Versions 1.1.0 and later are free for noncommercial use under
[PolyForm Noncommercial 1.0.0](LICENSE). Earlier MIT releases retain their terms.

[Open the web viewer](https://cobview.cobanov.dev/app/) · [App Store](https://apps.apple.com/app/id6842773471) · [Android APK](https://github.com/cobanov/cobview/releases/latest/download/cobview-android.apk) · [Windows x64 EXE](https://github.com/cobanov/cobview/releases/latest/download/cobview-windows-setup.exe) · [Windows x64 MSI](https://github.com/cobanov/cobview/releases/latest/download/cobview-windows.msi) · [Release notes](https://github.com/cobanov/cobview/releases/latest)

![Turbine in the CobView interactive viewer](www/img/og.png)

Drop a file, a model folder or a ZIP on [the homepage](https://cobview.cobanov.dev/) to open it in the browser.
Use Material, Clay and Wireframe to inspect a mesh. The camera menu offers six fixed views.
The installed apps include offline samples. The [development gallery](desktop/public/samples.json)
adds Satellite with two animation clips, Pulse with two mapped PNGs in a ZIP, Gearset with five 3MF parts,
Caldera with per-point color, a USDZ lamp and an STL vase alongside Turbine and Camera.

With the desktop and showcase dependencies installed, run `node showcase/gallery.mjs` in the repository
root to open each local file in Chrome and check its geometry, animations and textures. Add `--generate`
to regenerate the six new models and their previews from [procedural geometry](showcase/models.mjs).

## File support in 1.1.6

| File | Preview |
| --- | --- |
| GLB, glTF | Meshes, textures and clips, including Draco-compressed geometry. Select external buffers and images together, or open a ZIP. |
| OBJ | Select the OBJ, MTL and texture files together. Standalone geometry opens with a neutral material. |
| ZIP | First supported model, preserving relative paths. Up to 2,048 entries, 160 MiB per entry and 256 MiB total. Nested ZIPs are skipped. |
| STL, 3MF | Print geometry. STL defaults to millimeters and Z up. 3MF uses its declared unit. Slicer presets are ignored. |
| USDZ | 3D preview. Direct USDZ files also offer AR Quick Look on compatible physical iPhones and iPads. |
| PLY, DRC (Draco) | Meshes and point clouds, including vertex colors. |
| FBX | Compatible geometry, materials and clips via Three.js. Default units are centimeters. |
| STEP/STP, IGES/IGS | Triangulated CAD surfaces via local Open Cascade WebAssembly. No solid editing. |

Use a ZIP for duplicate texture names in separate folders. The native Apple picker accepts a model plus its files.
On Apple devices, simple assets use SceneKit. Draco models and the extended formats use the bundled offline web renderer.
CobView uses English on every platform, regardless of the device language.
Models, including their references, are read locally.

## What's here

| Folder | What |
| --- | --- |
| `App/`, `Sources/`, `Tests/` | The iPhone, iPad and Mac app uses SwiftUI, SceneKit and [GLTFKit2](https://github.com/warrenm/GLTFKit2). Project file from `project.yml` ([XcodeGen](https://github.com/yonaskolb/XcodeGen)). iOS 26+. |
| `desktop/` | The Windows app and the web version share a [three.js](https://threejs.org) viewer. Windows runs it in a [Tauri](https://tauri.app) window. |
| `android/` | Android 10+ app using the bundled WebGL 2 viewer and Android document picker. |
| `showcase/` | Interactive turbine preview with Three.js and MIT-licensed Stageshow components. |
| `www/` | The website, a Cloudflare Worker serving static files. |
| `tools/` | Scripts for App Store listings, screenshots and TestFlight uploads. |

## Build

The display name changed from Orbit to CobView in 1.1.6. The Apple, Android and Windows builds
keep `dev.cobanov.orbit` so existing installations can update in place. The Xcode project remains
`Orbit.xcodeproj`.

Use Node.js 22.12+ and npm. The XcodeGen step builds the embedded viewer. Run it again after editing the web code.

**Android** (JDK 21, Android SDK 36 and an up-to-date system WebView)

```bash
(cd desktop && npm ci && node --test loaders.test.js)
(cd android && ./gradlew assembleDebug lintDebug)
```

**iPhone, iPad, Mac**

```bash
xcodegen generate && open Orbit.xcodeproj
```

**Windows (and the web)**

```bash
cd desktop && npm install
npm run dev          # in the browser at http://localhost:5183
npx tauri dev        # in a window
npx tauri build      # installers in src-tauri/target/release/bundle
```

Every push to `desktop/` builds the Windows installers on GitHub Actions (`.github/workflows/windows.yml`).

**Website**

From the repository root, build the viewer and home page preview, then serve the site locally.

```bash
(cd desktop && npm ci && npm run build)
mkdir -p www/app && cp -R desktop/dist/. www/app/
(cd showcase && npm ci && npm run build)
python3 -m http.server 5199 --directory www
```

Cloudflare resolves the extensionless support and privacy links in production. Run `node showcase/check.mjs` to check the demo against the local server. See the [CobView identity guide](brand/README.md) for logo assets, colors and type.

Run `node showcase/social.mjs` to rebuild the link preview. Deploy the site and viewer with `zsh www/deploy.sh`.
The old domain uses a separate Worker in `tools/legacy-site`. It redirects links to CobView and serves the
current viewer at [the old viewer address](https://orbit.cobanov.dev/app/) for access to that origin’s local browser library.
Deploy it with `(cd tools/legacy-site && wrangler deploy)` once the new site is live.

## License

See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.txt). The original turbine and camera can be regenerated with Chrome using `node showcase/rotor.mjs` and `node showcase/camera.mjs` after installing the desktop and showcase dependencies.
Three.js, fflate and GLTFKit2 use MIT. Tauri offers MIT or Apache 2.0.
[occt-import-js](https://github.com/kovacsv/occt-import-js) 0.0.23 and Open Cascade are distributed separately in
`dist/cad/` with the bundled LGPL notices. The CAD reader can be rebuilt from its upstream sources and replaced by
substituting its JavaScript and WASM files in `desktop/public/cad` after the copy step and running `npx vite build` in `desktop/`.
See [Open Cascade licensing](https://dev.opencascade.org/resources/licensing).
