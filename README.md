# Catch the Rabbit Zaiko

Roblox prototype project organized as a source repo with Rojo.

## Included

- Gameplay/server code in `ServerScriptService` source files
- Client/UI code in `StarterGui` and `StarterPlayer` source files
- Imported runtime assets as `.rbxm`
- Rojo project file: `default.project.json`

## Not Included

- Generated place builds like `.rbxl` / `.rbxlx`
- Raw downloaded source assets like `.zip` / `.fbx`

## Build

Use Rojo to build the source project into a playable place file:

```powershell
rojo build default.project.json --output "Catch Zaiko SourceOnly.rbxlx"
```

## Main Asset Files

- `RabbitAvatar.rbxm`
- `HunterBotA.rbxm`
- `HunterBotB.rbxm`
