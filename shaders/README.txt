PS FPS SHADER V3

Purpose
- Vanilla-like Minecraft rendering with directional shadows only.
- Includes in-game stepped sliders for shadow distance and shadow-map texture resolution.
- Classic Iris/OptiFine shader stages: shadow, composite, final.
- No bloom, SSAO, volumetrics, PBR, custom sky, or color grading.

Default profile
- Shadow map: 2048 x 2048
- Shadow distance: 80 blocks
- Shadow render culling multiplier: 1.25
- Shadow bias: 0.0012000
- Shadow attenuation strength: 0.58
- Shadow sampling: one exact depth texel per screen pixel (no PCF blur kernel)

In-game controls
Options > Video Settings > Shader Packs > select this pack > Shader Pack Settings > SHADOWS
- Shadow Distance: stepped slider, 48 to 128 blocks (8-block increments).
- Shadow Texture Resolution: 512, 1024, 2048, or 4096 pixels.

Performance guidance
- Try 64-80 blocks and 1024 or 2048 texture resolution first on integrated GPUs.
- 4096 can be significantly more expensive and is not recommended for low-end GPUs.
- Changing options may trigger shader recompilation.

Texture clarification
- This option changes the shadow-map texture resolution only. It does not change Minecraft resource-pack/block texture resolution; that is controlled by the resource pack and Minecraft settings.

Compatibility
- Target: Minecraft Java 1.19.4 + Fabric + Iris 1.6.11 + Sodium 0.4.10.
- Uses classic shadow.vsh/fsh, composite.vsh/fsh, and final.vsh/fsh stages.
- Designed for Iris versions which support these classic stages and numeric shader options. Not every Minecraft/Iris pairing is guaranteed; always use Iris and Sodium builds matching the Minecraft version.
- Not for Bedrock Edition.

Validation
- ZIP structure and shader-option declarations inspected.
- No Minecraft runtime/compiler is available here, so in-game slider behavior and performance have not been runtime-tested in this environment.
