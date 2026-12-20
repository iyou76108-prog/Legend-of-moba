# Art pipeline and asset policy

The current playable foundation uses original procedural low-poly meshes to make the battlefield and combat readable while core systems are being built. These are development visuals, not the final 24 hero models.

Production art should be delivered as optimized GLB/glTF assets:
- heroes: rigged humanoid skeleton, separate material slots, LODs, animation clips;
- creeps: shared skeletons per unit class with faction material variants;
- towers / bases / neutral camps: static optimized meshes with collision proxies;
- environment: modular terrain, foliage and rock kits with mobile texture budgets;
- VFX: GPU particles only where useful; use low-overdraw alternatives on mobile.

Only integrate assets with a clear license permitting the intended commercial use. Keep the original license text, author, source URL and attribution requirements under assets/licenses/. Do not copy Dota 2 models, textures, sounds, maps or other proprietary game files.

Suggested budgets for the first Android target:
- hero mesh: target 15k–35k triangles, with 1–2 material sets and 1k–2k textures;
- creep mesh: target 2k–8k triangles;
- foliage: use MultiMesh / GPU instancing and low-cost materials;
- avoid expensive transparent layers and real-time shadow-casting lights on every unit.

Reference video: https://youtu.be/h5rwreQn7zI
The video page could not be inspected by the current web viewer during initial setup. Use user-provided screenshots or a directly accessible video file to lock the exact visual target before final art production.
