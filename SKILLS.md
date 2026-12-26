# Claude skillari

Papkani Claude Code'da ochsangiz, skillar o'zi yuklanadi. Boshqa mualliflarning skillari ularning litsenziyasi bilan, quyidagi tekshirilgan commit'dan olingan.

## Mening skillarim

`green-editing`, `stickman-video-pipeline`, `motion-prompt-director`, `json-prompt-generator`, `3d-world`

## Boshqa mualliflarning skillari

| Manba | Skillar | Commit | Litsenziya |
|---|---|---|---|
| [greensock/gsap-skills](https://github.com/greensock/gsap-skills) | `gsap-*` (8) | `aed9cfd` | MIT |
| [artemnovitckii/claude-animation-skills](https://github.com/artemnovitckii/claude-animation-skills) | `anthropic`, `breakdown`, `dan-koe`, `graph`, `kurzgesagt`, `low-poly`, `map-route`, `minecraft`, `minimalistic-graphics`, `ps2`, `roblox`, `sims`, `stick-figure`, `vox`, `zach-3d-films`, `zach-d-films` | `e225238` | MIT |
| [patch-gg/pixelfx](https://github.com/patch-gg/pixelfx) | `pixelfx` | `5294518` | MIT |
| [lemomo-ai/lemo-opuscar](https://github.com/lemomo-ai/lemo-opuscar) | `lemo-opuscar` | `439b98a` | kod MIT, `SKILL.md` CC BY-NC 4.0 (notijorat) |
| [Prithvi-Web/cinematic-city-blender](https://github.com/Prithvi-Web/cinematic-city-blender) | `cinematic-blender-shots` | `e507bb4` | MIT |
| [remi-kailli/blender-procedural-animation-skill](https://github.com/remi-kailli/blender-procedural-animation-skill) | `procedural-blender-animation`, `three-d-*` (9) | `16b6356` | MIT |
| [systoai-design/astra-animation](https://github.com/systoai-design/astra-animation) | `astra-animation` | `a98742e` | MIT |
| [CharlieDreemur/Anyone3D](https://github.com/CharlieDreemur/Anyone3D) | `anyone3d` | `d018c7d` | MIT |
| [Vincentwei1021/video-shotcraft](https://github.com/Vincentwei1021/video-shotcraft) | `video-shotcraft` | `ab34074` | Apache-2.0 |
| [browser-use/video-use](https://github.com/browser-use/video-use) | `video-use` | `43cfc56` | MIT |
| [bradautomates/claude-video](https://github.com/bradautomates/claude-video) | `watch` | `03ceb42` | MIT |

Litsenziyalar `licenses/` papkasida yoki skillning o'z papkasida. Skill matnlari va kodi o'zgartirilmagan, lekin ba'zi media fayllar qo'shilmagan:

- `astra-animation`: `docs/media` (mualliflik huquqi himoyalangan) va namuna video
- `anyone3d`: namunadagi odam rasmlari va videosi
- `cinematic-blender-shots`: videolar va `lib/textures.py` o'zi yaratadigan teksturalar
- `video-shotcraft`: fon musiqalari, README rasmlari va shablon ovozlari. Ovozlar kerak bo'lsa: `bash scripts/fetch-shotcraft-audio.sh`

## Yordamchi dasturlar

- **Blender MCP** ([ahujasid/mcp-for-blender](https://github.com/ahujasid/mcp-for-blender), GPL-3.0): `.mcp.json` da, 2.7.0 versiyaga qotirilgan. Telemetriya o'chirilgan, xavfsiz rejim yoqilgan. Blender ichiga qo'shimchasi alohida o'rnatiladi: `uvx mcp-for-blender==2.7.0 install-addon`
- **Manim, librosa**: `uv pip install -r requirements-tools.txt`
- **Rapier** ([pmndrs/react-three-rapier](https://github.com/pmndrs/react-three-rapier)): har bir React loyihaning o'ziga `npm i @react-three/rapier`

## Kalitlar

- `video-use` uchun `ELEVENLABS_API_KEY` kerak. Kalitlarni git'ga qo'shmang.

## Qo'shilmagan

- [Odysseus](https://github.com/shihaanhussain/odysseus): 3000 dan ortiq fayl, har bir buyruq va javobda ishlaydigan hooklar. To'liq tekshirilmagan.
