# Roblox Build System

Building and editing system for Roblox that allows placing walls, floors, and ramps, as well as changing the format of buildings through selectable regions.

## Features

- Real-time translucent building preview.
- Raycast-based positioning at the camera's center.
- Support for wall, floor, and ramp tools.
- Ownership tracking of buildings per player.
- Editing via `ProximityPrompt`.
- Nine selectable regions grid.
- Variations such as halves, door opening, and default format.
- Basic protection to prevent another player from opening the edit menu.

The `.rbxl` file already contains the structure and objects necessary to run the system.

## Scripts

### `Client.lua`

Initializes the building and editing modules on the client.

### `Server.lua`

Initializes the building and editing services on the server.

### `BuildConttrolers.lua`

Controls the local preview, detects equipped tools, calculates the `CFrame` with raycast, and sends the placement request.

| Tool Attribute | Model |
|---|---|
| `WallTool` | `WallModel` |
| `FloorTool` | `FloorModel` |
| `RampTool` | `RampModel` |

The left click places the current building.

### `BuildService.lua`

Clones the requested model, positions it in the `Workspace`, saves its `OriginalCFrame`, and registers the object as belonging to the player.

Ownership is only stored during the current server session.

### `EditConttrolers.lua`

Displays the selection regions, processes player clicks, and sends the selected indices to the server.

- Left click: selects or deselects a region.
- Right click: confirms the selection and ends editing.

### `EditService.lua`

Validates the owner when activating the prompt, interprets the selected combination, and replaces the `PrimaryPart` with the corresponding variation.

```text
1 2 3
4 5 6
7 8 9
```

| Selection | Division |
|---|---|
| `1, 2, 3` | `HalfDown` |
| `7, 8, 9` | `HalfUpper` |
| `1, 4, 7` | `HalfLeft` |
| `3, 6, 9` | `HalfRight` |
| `5, 8` | `WallDoor` |
| Other | `Default` |

## Remotes

### `Place` — RemoteEvent

```text
Client → Server
```

Sends the calculated `CFrame` and the model name. The server clones and positions the building.

### `SelectionBox` — RemoteFunction

```text
Server → Client: opens editing mode
Client → Server: sends the model and the selected regions
```

## Models

The templates work with the following existing elements in the `.rbxl`:

- `PrimaryPart`: preview and main geometry.
- `OriginalCFrame`: preserves position and rotation.
- `ProximityPrompt`: starts editing.
- `Selections`: contains the clickable regions.
- `DivisionsFolder`: references the building variations.

The parts inside `Selections` use the attributes:

- `SelectionPart`: region index.
- `IsSelected`: current selection state.

Editable prompts are identified by the `EditPrompt` tag from `CollectionService`.

## Flow

```text
Equipped tool
→ local preview
→ camera raycast
→ Place:FireServer
→ clone and server registration
→ ProximityPrompt
→ SelectionBox:InvokeClient
→ selection of regions
→ SelectionBox:InvokeServer
→ PrimaryPart swap
```

## Testing

In the `.rbxl` file:

1. Equip each tool and confirm that the preview follows the crosshair.
2. Place wall, floor, and ramp with the left click.
3. Unequip the tool and confirm that the preview disappears.
4. Activate the prompt of a building you own.
5. Test all combinations from the divisions table.
6. Use two players to verify that a player cannot open the edit menu of another player's building.
7. Edit the same model repeatedly and confirm that position, rotation, and prompt continue to function.

## Notes

- There is no building persistence between servers.
- The server still trusts the `CFrame`, model name, and selections sent by the client.
- The preview only utilizes the `PrimaryPart` of the template.
- Some additional validations would be required for production use.
