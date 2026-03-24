Project handoff: Roblox game "Catch Zaiko"

You are taking over an in-progress Roblox Studio project written in Luau.

Primary goal:
Stabilize, clean up, and continue development of the Roblox game "Catch Zaiko" without changing the intended gameplay.

High-level game concept:
- Multiplayer round-based chase game.
- Minimum 2 players.
- One random player becomes the Rabbit (Zaiko).
- All other players are Hunters.
- Hunters spawn in a pen.
- Rabbit spawns somewhere else on the map.
- A round starts after a random countdown.
- Rabbit can throw carrots at players.
- Hunters can buy gadgets such as banana trap, net, energy drink, shield.
- Hunters should catch the rabbit by touching it.
- Rabbit wins if it survives until round end.

Current gameplay rules:
- Rabbit gets CarrotLauncher.
- Carrots slow targets.
- Players have HP and lose HP when hit by carrots.
- After 3 carrot hits, a player respawns in the pen.
- Shield absorbs one carrot hit.
- Banana trap respawns whoever steps on it.
- Net immobilizes a target briefly.
- EnergyDrink gives speed boost.
- Shop uses coins.
- Coins are awarded after rounds.
- Portals should be circular portals with a spiral visual and should teleport the player to a random location on the map.
- Terrain grass should appear lower / less visually noisy.
- Shop UI should look cleaner and more polished than the current rough left-side menu.

Important current design direction:
- Keep the project modular.
- Builder logic for the arena should stay separate from runtime logic.
- Runtime logic should be resilient and not crash if arena objects are created slightly later.
- Do not replace gameplay with a different design.
- Improve the current structure instead of redesigning from scratch.

Current intended Explorer structure:

ReplicatedStorage
  RemoteEvents
    StartRound
    AnnounceRoles
    UpdateCountdown
    ThrowCarrot
    PlaceBanana
    PurchaseItem
    UpdateCoins
    UseEnergyDrink
    ThrowNet
  Config
    RoundLength
    CountdownMin
    CountdownMax
    CarrotSpeed
    SlowDuration
    SlowWalk
    NormalWalk
    DrinkDuration
    DrinkBoost
    Shop
      Banana
      EnergyDrink
      Net
      Shield

ServerStorage
  Tools
    CarrotLauncher
      LocalScript
    BananaTool
      LocalScript
    EnergyDrinkTool
      LocalScript
    NetTool
      LocalScript
    ShieldTool

ServerScriptService
  BootstrapRemotesAndConfig
  GameManager
  CarrotServer
  BananaServer
  GadgetServer or GadgetsServer
  EconomyServer
  TerrainTweaks
  FarmArena
    FarmArenaBuilder
    InitFarmArena
    ArenaRuntime

StarterGui
  ShopGui
    LocalScript
  CatchZaikoUI (may be created dynamically by RoundClient if missing)

StarterPlayer
  StarterPlayerScripts
    RoundClient

Known issues / context:
- There was a runtime error in ArenaRuntime caused by FarmArena not existing yet when the script started.
- ArenaRuntime should safely wait for or build FarmArena if missing.
- The old portal system used simple cubes and PortalLink pairing.
- The desired new portal system is:
  - circular portal ring
  - portal plane with spiral visual
  - random teleport to any valid teleport point on the map
  - optional subtle animation of the spiral
- The shop currently works functionally but looks ugly and should be visually improved.
- Terrain decoration should be reduced so grass feels lower.
- CatchZaikoUI was missing at one point, so RoundClient should be able to create it dynamically if it does not exist.

Your tasks:
1. Audit the entire current project structure and identify mismatches between expected structure and actual implementation.
2. Fix startup ordering issues safely.
3. Ensure FarmArenaBuilder, InitFarmArena, and ArenaRuntime work together without nil-reference startup errors.
4. Replace old portal implementation with circular portal visuals and random teleport behavior.
5. Improve the shop UI while keeping the current shop functionality and event wiring.
6. Keep or improve self-healing behavior for UI creation where appropriate.
7. Verify carrot hit logic, HP logic, respawn logic, banana trap logic, energy drink logic, net logic, shield logic, and coin reward logic.
8. Add code comments where needed.
9. Refactor only where it improves stability or readability.
10. Do not remove working mechanics just to simplify the code.

Coding rules:
- Use clean Luau.
- Preserve gameplay behavior unless explicitly changing a bug.
- Prefer defensive checks over assumptions.
- Keep files modular.
- Do not rename major gameplay concepts unless necessary.
- If a placeholder asset is used, leave a clear TODO comment.
- Explain every important change you make.

Expected output:
- A list of issues found.
- The files you changed.
- Updated code for each changed file.
- A short explanation of why each change was made.
- Any remaining TODO items.

Current visual priorities:
- Better portals
- Better shop appearance
- Lower-looking grass / cleaner terrain visuals
- Keep map readable for chase gameplay

Please start by inspecting the current project and giving me:
1. a short architecture summary,
2. a list of likely bugs or weak points,
3. a concrete implementation plan,
then proceed with fixes.

Notes:
- This is a Roblox Studio project, not a generic Lua project.
- Use Luau APIs and Roblox object model correctly.
- Do not assume external frameworks unless they already exist in the project.
- If there is a startup dependency issue, solve it in code rather than requiring manual ordering.
- If visual assets are missing, use placeholders but mark them clearly.