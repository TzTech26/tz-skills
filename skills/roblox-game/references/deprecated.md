# Deprecated and wrong APIs

Checked against create.roblox.com and the Roblox/creator-docs source on 2026-12-01. "Not real" means the name
does not exist even though some guides use it.

| Do not use | Use | Note |
|---|---|---|
| `wait()`, `spawn()`, `delay()` | `task.wait`, `task.spawn`, `task.delay` | deprecated globals |
| `ypcall`, `elapsedTime`, `version`, `stats()` | `pcall`, `os.clock`, `game:GetService("Stats")` | deprecated |
| `tick()` | `os.clock()` (durations), `os.time()`, `DateTime` | discouraged, not tagged |
| `Model:SetPrimaryPartCFrame` | `PivotTo` | |
| `Model:GetPrimaryPartCFrame`, `GetModelCFrame` | `GetPivot` (or `GetBoundingBox`) | |
| `Model:GetModelSize` | `GetExtentsSize` | |
| `Model:MoveTo` for exact placement | `PivotTo` | not deprecated, but pushes up when blocked and drops rotation |
| `MakeJoints`, `BreakJoints`, Glue/Weld/Hinge surfaces | `WeldConstraint`, `HingeConstraint`; destroy joints from `GetJoints()` | `SurfaceType` is cosmetic only |
| `FindPartOnRay` and variants, `Ray.new` queries | `WorldRoot:Raycast` + `RaycastParams` | |
| `FindPartsInRegion3` and variants, `IsRegion3Empty` | `GetPartBoundsInBox` / `GetPartsInPart` + `OverlapParams` | |
| `OverlapParams.FilterType`, `FilterDescendantsInstances`, `AddToFilter` | `ExcludeInstances` / `IncludeInstances` | superseded |
| `BodyPosition`, `BodyVelocity`, `BodyGyro`, other BodyMovers | mover constraints (`AlignPosition`, `LinearVelocity`, `AlignOrientation`...) | |
| `BasePart.Velocity`, `RotVelocity` | `AssemblyLinearVelocity`, `AssemblyAngularVelocity` | |
| `Elasticity`, `Friction`, `SpecificGravity` | `CustomPhysicalProperties` | |
| `CollisionGroupId` | `CollisionGroup` (string) | |
| `BasePart:GetRootPart` | `AssemblyRootPart` | |
| `Humanoid:LoadAnimation` | `Animator:LoadAnimation` | |
| `Lighting.Technology` | `LightingStyle` + `PrioritizeLightingQuality` (Studio only) | Compatibility became ColorGradingEffect Retro |
| `Lighting.Outlines`, `ShadowColor`, `GetMoonPhase` | nothing | no effect |
| `Hint` | TextLabel in a ScreenGui | |
| `Workspace.FilteringEnabled` | nothing | always on |
| `ChangeHistoryService:SetWaypoint` | `TryBeginRecording` / `FinishRecording` | "deprecated soon" |
| `Camera.CoordinateFrame`, `Camera:Interpolate` | `Camera.CFrame`, `TweenService` | |
| Terrain `SetCell`, `GetCell`, `SetCells`, autowedge, water cells | `Fill*`, `WriteVoxels` | |
| `GlobalDataStore.OnUpdate` | `MessagingService` | |
| `MarketplaceService:GetProductInfo`, `PlayerOwnsAsset`, `PlayerOwnsBundle`, `PromptPremiumPurchase` | the `...Async` versions, `PromptRobloxSubscriptionPurchase` | |
| `ContextActionService:BindAction` and binds | Input Action System | planned for deprecation |
| `GuiService:IsTenFootInterface`, `IsModalDialog`, `IsWindows` | `ViewportDisplaySize`, `PreferredInput` | |
| `UserInputService.ModalEnabled` | `GuiService.TouchControlsEnabled` | |
| `Instance:Remove`, lowercase `clone`, `destroy`, `children`, `findFirstChild` | `Destroy`, `Clone`, `GetChildren`, `FindFirstChild` | |
| Setting `StreamingEnabled` or streaming radii from a script | Studio properties | not scriptable |
| Engagement-based (Premium) payouts | Creator Rewards | ended 2025-07-24 |
| **Not real:** `Workspace.SetNetworkOwnerAuto`, `GuiService.SelectedObjectChanged`, `UIFlexLayout` | `BasePart:SetNetworkOwnershipAuto`, `GetPropertyChangedSignal("SelectedObject")`, `UIListLayout` flex + `UIFlexItem` | |

## Libraries

| Do not start with | Use |
|---|---|
| Knit (archived) | a plain init/start loader |
| ProfileService (unsupported) | ProfileStore |
| TestEZ (archived) | Jest Roblox |
| Roact (archived) | React Luau, Vide or Fusion |
| Aftman (archived) | Rokit |

## Unconfirmed

Some guides say `Player:LoadCharacter` is deprecated for `LoadCharacterAsync`, and `ReserveServerAsync` for
`TeleportOptions.ReservedServerId`. Check the reference page before changing working code.
