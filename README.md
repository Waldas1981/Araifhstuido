# Roblox dark-survival game starter

## Direction

The planned game is a **small survival-horror experience in an abandoned radio station**. A good first playable slice is: explore a few rooms, find a fuse, restore power, tune the radio to a signal, and avoid a threat while finding the exit. Keep the first version short and testable before adding more rooms, puzzles, or multiplayer.

> **Current code status:** the Luau files in `src/` are still a separate Tower Defence prototype, not the radio-station horror game. Its map and scripts are kept as a working example for now. The horror game design and tool guide are below; the next coding step is to replace that prototype with the horror-game loop.

## Run the existing Tower Defence prototype

**With Roblox Studio only:**

1. Open a new **Baseplate** place in Studio.
2. Create a `Script` in `ServerScriptService`, name it `Main`, and copy `src/ServerScriptService/Main.server.lua` into it.
3. Create a `LocalScript` in `StarterPlayer > StarterPlayerScripts`, name it `Main`, and copy `src/StarterPlayer/StarterPlayerScripts/Main.client.lua` into it.
4. Press **Play**. The server script creates a test map, HUD state, remotes, waves, enemies and towers. Click **Place Basic Tower** and click/tap an open patch of grass away from the path.

`default.project.json` is included for Rojo workflows; ignore it when following the manual Studio steps. Use Studio's **Output** window to inspect errors. Keep experiments in a private test place.

## Free toolkit for the horror project

Free tiers, account requirements, export access and licenses can change. Check the linked official page and the license for the **specific asset** before using it in a published experience. “Free to generate” does not necessarily mean “free to download or redistribute.”

### Scripts and Roblox systems

| Tool | Good for | Notes |
| --- | --- | --- |
| [Roblox Studio](https://create.roblox.com/docs/studio) | Building the map, writing Luau, UI, animation, testing and publishing | Start here. Studio is Roblox's official creation app; its built-in Assistant can help explain or draft work, but review and test everything it generates. |
| [Roblox scripting docs](https://create.roblox.com/docs/scripting) | Learning Luau and Roblox services | First-party API reference and tutorials. |
| [Luau Playground](https://play.luau.org/) | Practising basic Luau in a browser | Useful for language basics; Roblox services, Instances and game behavior need Studio. |
| [Roblox Creator Store](https://create.roblox.com/store/) | Finding Roblox models, audio, images and plugins | Filter for free items and inspect imported models/scripts before using them. |

**Assistant prompt to adapt:**

> Help me build a Roblox survival-horror flashlight for an abandoned radio station. Explain where each object and script belongs. Keep battery and important game state server-authoritative, validate every client request on the server, and explain how I can test it in Studio.

### UI and 2D art

| Tool | Good for | Notes |
| --- | --- | --- |
| [Photopea](https://www.photopea.com/) | Editing icons, menu backgrounds and transparent PNGs | Browser editor with a free ad-supported option. The site says editing runs locally in your browser; avoid uploading private or sensitive material regardless. |
| [Penpot](https://penpot.app/) | Planning menu and HUD layouts | Browser-based design/prototyping tool with a free option; check current account and plan limits. |
| [Piskel](https://www.piskelapp.com/) | Pixel-art icons and sprite sheets | Browser pixel-art editor; check its current export and privacy details. |
| [Kenney UI Pack](https://kenney.nl/assets/ui-pack) | Ready-made UI pieces to customise | The pack is labelled CC0 on its asset page; re-check the license on the exact pack you download. |
| [Excalidraw](https://excalidraw.com/) | Sketching room layouts, monster routes and puzzles | Handy for a quick map plan before building in 3D. |

Export your own images as PNG, import them into Studio, and use `ImageLabel` or `ImageButton`. For in-game fade, slide, pulse and health-bar transitions, use Roblox's documented [UI TweenService workflow](https://create.roblox.com/docs/ui/animation)—it is scripted animation, not a separate one-click animation app.

### Models, maps and textures

| Tool | Good for | Notes |
| --- | --- | --- |
| [Blockbench](https://web.blockbench.net/) | Low-poly radios, keys, lockers, props and simple characters | Free model editor. Try its generic model exports and confirm the chosen format imports correctly. |
| [Blender](https://www.blender.org/) | More advanced modelling, rigging and animation | Free/open-source desktop app; more powerful, with a steeper learning curve. |
| [Kenney Graveyard Kit](https://kenney.nl/assets/graveyard-kit) | Graveyard props for an outdoor section | Check the exact pack's license; Kenney marks many packs CC0. |
| [Quaternius Modular Ruins](https://quaternius.com/packs/ultimatemodularruins.html) | Ruins and dungeon pieces | Check the current pack license and whether the download format suits Roblox. |
| [Poly Haven](https://polyhaven.com/) and [ambientCG](https://ambientcg.com/) | Concrete, stone, metal, wood and other textures | Both state that their downloadable assets are CC0; check the asset page and keep source notes anyway. |
| [Watabou Mansion Generator](https://watabou.itch.io/procgen-mansion) | Generating mansion floor-plan ideas | Treat its output as a reference to rebuild in Studio, not as a ready-to-import Roblox map. |
| [Meshy](https://www.meshy.ai/) | Optional AI-generated 3D props | Free access is limited. The [current free-plan page](https://help.meshy.ai/en/articles/15696428-what-is-included-on-the-free-plan) states monthly credits and download limits, that free downloads are limited to untextured Meshy 6 Lite models, and that free-plan models use CC BY 4.0 attribution. Re-check before generating; if used, keep the required credit with the game. |

Roblox Studio's [3D Importer](https://create.roblox.com/docs/studio/importer) supports `.fbx`, `.obj`, and `.gltf` mesh imports, among other asset types. Check its current mesh requirements and review import warnings. Studio also has built-in material and texture-generation tools.

### Character animation

- **[Roblox Animation Editor](https://create.roblox.com/docs/animation/editor):** Make a monster's idle, walk and attack animation directly in Studio.
- **[Roblox Animation Capture](https://create.roblox.com/docs/animation/capture):** Roblox documents capturing face movement and generating full-body animation keyframes from video. Body capture is for R15 rigs and may require enabling a Studio beta feature. Only record or upload footage you have permission to use.
- **[Mixamo](https://www.mixamo.com/):** Adobe's FAQ says Mixamo is free with an Adobe ID, supports humanoid rigging/animation, and allows use in games. It is not designed for creatures with extra limbs, and Roblox rigs may need adjustments. Read Adobe's applicable [terms/FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html) before using or distributing files; the FAQ page is dated 2021, so verify current terms rather than assuming it is up to date.

### Sound and music

- **[ChipTone](https://sfbgames.itch.io/chiptone):** Generate short effects such as key pickups, radio static and electrical buzzes.
- **[BeepBox](https://www.beepbox.co/):** Compose simple music loops in a browser.
- **[Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds):** A possible source for menu/button sounds; check the pack's license.
- **[Audacity](https://www.audacityteam.org/):** Free/open-source desktop app for editing and mixing your own recordings.
- **[Roblox Creator Store](https://create.roblox.com/store/):** Search for audio already available on Roblox and verify the individual asset's permissions and price.

Record your own ambience where possible: ventilation hum, footsteps, switches and radio tuning can make the station feel distinctive without borrowing copyrighted music.

## A safe, practical workflow

1. Build one greybox level in Studio with plain parts: lobby, control room, generator room, one locked door, and an exit.
2. Implement one short gameplay loop before adding art: find fuse → restore power → tune radio → exit.
3. Add a flashlight and one simple threat. Keep rewards, battery state and critical interactions validated by the server; treat every client request as untrusted.
4. Make a rough UI in Studio first. Use Penpot/Photopea for polish only after the layout works on desktop and mobile.
5. Make original props in Blockbench/Blender or use assets whose creator, license and import requirements you have checked. Keep a credits list as you go.
6. Test privately, inspect Studio's Output, and make backups before publishing.

## Safety and licensing checklist

- Download apps only from their official sites or verified stores. Avoid “free Robux” generators, cracked apps, unofficial launchers, and sites asking for your Roblox password, browser cookies or verification codes.
- A model may include scripts. Inspect every `Script`, `LocalScript` and `ModuleScript` in an imported model. Remove code you cannot explain; be especially cautious of obfuscated code, unexpected `require(assetId)`, `loadstring`, or scripts that load code/assets at runtime.
- Treat plugins as code running inside Studio. Install as few as possible; check the creator, source, reputation and update history.
- Never paste AI-generated code straight into a published game. Understand it, test it in a private place, and check the current Roblox documentation.
- Validate currency, damage, inventory, purchases and progression on the server. Do not trust values sent by a client or a `RemoteEvent` without server-side checks.
- “Found online,” “AI-generated,” and “free download” do not automatically grant reuse rights. Read each license, meet attribution requirements, and avoid copyrighted characters, logos, images and music unless you have permission.
- Keep personal information, passwords and private keys out of scripts and public files. Publishing and account eligibility requirements can change; check Roblox's [publishing guidance](https://create.roblox.com/docs/production/publishing/publish-games-and-places).

## Next development milestone

The first target is a single abandoned radio-station level with a working flashlight, one fuse-and-power puzzle, one radio interaction, an exit, and a basic threat. The current scripts are still Tower Defence, so replacing them with the horror prototype is a separate next step. No third-party models, generated images, or sounds have been downloaded into this repository yet.
