# Art pipeline and asset policy

## Integrated licensed characters

The project uses the KayKit Adventurers Character Pack as an initial external submodule:
- Source: https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
- Models: Knight, Barbarian, Mage, Rogue, Rogue Hooded (GLB)
- License: CC0 1.0, allowing commercial use.
- The pack contains rigged characters and animation clips. The project attempts to play an Idle clip when imported.

The pack has five base characters, not the final 24 unique hero models. It is an initial real-art foundation; individual heroes still need their own silhouettes, gear, materials, animation tuning, and effects.

## Remaining production art

- heroes: original rigged humanoid skeletons, distinct weapons, materials, LODs, animation clips;
- creeps: shared skeletons per unit class with faction material variants;
- towers / bases / neutral camps: optimized static meshes with collision proxies;
- environment: modular terrain, foliage and rock kits with mobile texture budgets;
- VFX: GPU particles only where useful; use low-overdraw alternatives on mobile.

Only integrate assets with a clear license permitting the intended commercial use. Keep the original license text and attribution terms with each source pack. Do not copy Dota 2 models, textures, sounds, maps or other proprietary game files.

Suggested budgets for the first Android target:
- hero mesh: target 15k–35k triangles, with 1–2 material sets and 1k–2k textures;
- creep mesh: target 2k–8k triangles;
- foliage: use MultiMesh / GPU instancing and low-cost materials;
- avoid expensive transparent layers and real-time shadow-casting lights on every unit.

Reference video: https://youtu.be/h5rwreQn7zI
The video page could not be inspected with the current viewer. Use user-provided screenshots or a directly accessible video file to lock the exact visual target before final art production.
