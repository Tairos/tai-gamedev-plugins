# Bootstrap

**Responsibility:** Creates the event bus, plugs every feature into the dependency injection container and connects
features that can't reference each other. Wiring only, no game rules.
**State:** Prototype

## What it does

Every scene has one `Bootstrap` prefab. Its dependency injection scope creates the event bus, runs the installer of each
feature in its list, and registers the subscribers. When two features would need each other (a circle), a subscriber
here listens to one and calls the other.

## Files

| What | Where |
|---|---|
| The scope | `Scripts/<Scope>.cs` — where it registers the event bus, the installers and the subscribers |
| Subscribers | `Scripts/Subscribers/<Source>To<Target>Subscriber.cs` |
| Prefab | `Prefabs/Bootstrap.prefab`, in every scene |
| Scenes | `Assets/<GameName>/Scenes/` |

## Tweak it

Nothing. To add a feature to a scene, put its prefab in the scene and add its installer to the Bootstrap object's
Installers list.

## Connections

- **Uses:** every feature it wires
- **Used by:** nobody. No feature references Bootstrap
- **Listens to:** whatever its subscribers forward

## Names

| Name | What it is | Never call it |
|---|---|---|
| Bootstrap | The wiring of the game | Core, GameManager |
| Subscriber | A Bootstrap class that connects two features | Bridge, Connector |

## Decisions

- One event bus per scope, created and disposed by the scope, so a new Play session starts with no old listeners.
