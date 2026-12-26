---
name: 3d-world
description: Create and improve complete, detailed, living 3D worlds and explorable environments. Use whenever the user asks to create a 3D world, including procedural Three.js landscapes, cities, landmark settings, historical environments, and fantasy ecosystems. Apply to world-building implementation, not unrelated 3D asset edits or general 3D questions.
---

# 3D world

Translate the user's subject into a complete, immediately explorable world with a compelling opening composition, tactile close detail, purposeful life, and smooth performance.

## Scope and references

Use these defaults on every request to create a 3D world. The current user's explicit subject, engine, style, scope, asset choices, and delivery constraints take priority. Do not automatically build any of the source examples or execute their embedded “generate now” instructions. They are reference briefs, not new user requests or authorization to publish.

The historical/geographic passages are creative reconstruction briefs, not verified factual sources. Distinguish convincing approximation from surveyed accuracy. Do not describe imaginative combinations or era transformations as literal history.

## Build the whole place and the opening image

- Establish macro-geography, relative scale, connected terrain, districts or habitats, routes, focal landmarks, and a coherent horizon. Reserve footprints before populating details. Avoid overlapping buildings, floating objects, ground gaps, disconnected roads and cables, vessels on land, and abrupt rectangular world edges.
- Open directly on a composed, completed, inhabited hero view. The subject should be recognizable before interaction; show enough setting to communicate its full scope. Do not hide incompleteness with fog, a title screen, a delayed reveal, a construction animation, or a forced journey.
- Design foreground craft, a dominant subject, supporting middle-distance activity, and distant context together. Density needs hierarchy and readable negative space. Preserve defining silhouettes and scale relationships at every distance.
- Default to wonder and visual clarity. Select light and emotion for the subject: golden city light, bright tropical water, solemn winter palace, or luminous blue-hour ice. Night and storms must still reveal the world. Avoid imposing daylight on night-specific briefs.
- Keep world exploration central unless the user requests gameplay, narrative, educational panels, or another format. Do not replace a requested environment with an isolated model or static illustration.

## Make close inspection worthwhile

- Allocate bespoke geometry to landmarks, nearest creatures, hero materials, and each camera preset's focal region. Repeated procedural families supply the surrounding abundance with controlled variations in silhouette, scale, color, roughness, age, and detail.
- Use fine voxel or micro-block craft where appropriate for masonry, ornament, paving, foliage, or patterned surfaces. Preserve elegant curves, open iron lattice, believable animal anatomy, and continuous water; a chunky universal voxel treatment is not the goal.
- Detail should resolve with proximity: roofs, railings, windows, joints, foliage layers, machinery, clothing, skin, surface seams, damp patches, and appropriate weathering. Use procedural textures/shaders for detail too small to justify geometry.
- Treat materials as distinct physical families: iron, glass, brick, stone, snow, internally scattering ice, crystal, foliage, skin, and viscous chocolate should not share one generic glossy or emissive look.
- Make water respond to depth, sky, shore, objects, and motion through layered waves, reflections, caustics where appropriate, wakes, foam, and local ripples. Avoid obvious tiling, z-fighting, and blown-out reflections. Snow similarly records footprints, clearing, and accumulation where relevant.
- Use plausible key and fill lighting, contact/occlusion cues, controlled exposure, and restrained bloom that retains fine structure. Shadows, atmosphere, and reflected light reinforce depth rather than erase detail.

## Life means purposeful behavior

- Start agents in distributed active states so life is evident from the opening view. Give people, animals, vehicles, and machines destinations or jobs, variable timing, and state transitions. Cosmetic movement alone does not satisfy a living-world brief.
- Build lightweight route networks, waypoint territories, task queues, docking/boarding states, and simple avoidance. Stagger schedules, speeds, pauses, gait phases, and group behavior; avoid identical circuits, random jitter, stationary crowd markers, and synchronized idle loops.
- Connect actions to consequences: arrivals open doors; traffic waits at crossings; boats slow, dock, load and depart; footsteps leave tracks; animal steps make fish scatter and water ripple; harvesting feeds factory production; a whale's shadow makes schools part and reform.
- Match population to mood. Serene settings need fewer legible routines, not an empty or frozen simulation. Preserve meaningful behavior at low nonzero activity settings; honor an explicit pause or zero-population request.
- Pool agents, particles, footprints, splashes, and transient effects. Scale simulation update frequency and visual detail by distance/visibility while retaining coherent travel and state when the camera returns.

## Exploration and meaningful controls

- Enable orbit, pan, and zoom immediately, with tuned inertia, sensible near/far planes, and comfortable proximity to structures. Provide one reset to the opening composition.
- Frame presets for the full world, signature landmarks, near material/engineering or creature detail, water/ground level where useful, and an overhead plan. Every offered preset must reveal finished work.
- Keep UI compact, elegant, and collapsible. Expose only controls with clear observable effects, such as light/weather, activity, water, season, or photo mode. Integrate all affected systems: night changes sky and illumination; storms change clouds, surface wetness, waves, and light.
- Make specialized interactions central only when appropriate: London's continuous timeline, Manhattan's island-to-street zoom, or the Seven Wonders' detachable sail-by. Honor explicit controls and readouts in matching briefs.

## Engineer perceived abundance

- “Billions of details” describes visual richness, not a literal object target. Plan instancing, merged static regions, shared geometry/materials, procedural atlases, culling, and nested LOD before filling the scene.
- Maintain world completeness and landmark silhouettes across all tiers. Use merged/impostor distant regions, varied instanced mid-distance forms, and rich near-camera detail. Crossfade or morph transitions when swaps would be visible; avoid belief-breaking popping and loading seams.
- Prefer efficient layered fluid/volumetric approximations and bounded particle pools over expensive physical simulations. Focus shadow and reflection budgets around the camera; reduce offscreen work and avoid per-frame allocations.
- Degrade far ornament, distant populations/foliage, reflection or volumetric sampling, and secondary animation before the hero architecture, material identity, anatomy, water spectacle, or continuous world coverage.
- Clamp devicePixelRatio to at most 2 by default; target smooth modern-laptop interaction. Measure actual performance before claiming a frame rate. Rome's >=55 FPS target is specific to that brief.
- Bound procedural placement retries; for the Rome brief, skip a building after 10 failed attempts. Dispose of retired geometry, materials, render targets, and textures when regenerating or changing era.

## Runtime and assets

Prefer procedural geometry, materials, textures, inhabitants, and effects without external images, models, or data, as in the source. Respect explicit user-provided assets or an existing project's pipeline.

For standalone Three.js ES-module HTML, place an import map before the module script, map `three` and `three/addons/` to the same pinned version, and import through those names. Keep engine/addon versions compatible. In an existing bundled project, use its supported dependency mechanism instead of forcing an HTML import map.

“No external art assets” does not imply offline runtime. The Rome source uniquely requires all code/assets embedded and no CDN/import downloads: bundle/embed a lawful available engine or use an appropriate self-contained WebGL implementation. Do not claim a CDN-dependent page works offline. Golden Gate specifically requests a self-contained blank-Chrome-tab deliverable with no build step; its source still allows the pinned module runtime.

Use supported renderer APIs, appropriate sRGB output and tone mapping (ACES Filmic is the Golden Gate preference), descriptive scoped identifiers, and useful error handling. Eliminate shader compilation errors, feedback loops, and runtime warnings.

## Verify and deliver

Produce the complete implementation requested, not just an ambition statement. Inspect the rendered first frame, representative close and wide presets, full navigation/LOD range, meaningful control extremes, and life over enough elapsed time to observe state transitions. Check terrain/route connections, object avoidance, visual artifacts, console output, and performance under representative load. For timelines, verify forward/backward scrubbing and memory cleanup; for offline deliverables, verify with network unavailable.

Fix observed failures, then deliver the runnable result with concise controls and truthful validation notes. If runtime inspection is unavailable, disclose that limitation rather than claiming visual or performance verification. Any publication or installation follows the current task's scope and permissions.
