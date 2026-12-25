[Back to the index](../README.md)

# Components: Gameplay

## Networked

Since 0.81.0.

Replicates the entity in a multiplayer session (docs/MULTIPLAYER.md): the server owns its state and sends the fields listed here to the clients. Without a session it does nothing.

| Field | Type | Default | Description |
|---|---|---|---|
| `fields` | json | `[]` | What travels: a list of "Component.field", a whole component ("Health" or "Health.*") or a field of the entity's script instance ("Script.score"). Empty (default) = Transform.position and Transform.rotation. |
| `rate` | float | `20.0` | 1..120: how many times a second its changes are sent at most. Default 20. Range 1.0..120.0. |
| `priority` | float | `1.0` | 0.01..100: its share when the send budget does not fit everything; priority x time waiting x closeness decides who goes first. Default 1. Range 0.01..100.0. |
| `owner` | int | `0` | The peer that controls it: 0 (default) = the server. A client always receives what it owns, and only its owner may make the remote calls on it that are limited to the owner. Range 0..65535. |
| `relevance` | enum: distance \| team \| always \| owner | `"distance"` | Which clients get it: distance (default; near the client's own entities or its view point), team (clients of the same `team`), always, or owner (only its owner). |
| `distance` | float | `0.0` | Relevance distance in world units for relevance "distance"; 0 (default) = the session's radius. Range 0.0..10000000.0. |
| `team` | int | `0` | The team for relevance "team". Range 0..65535. |
| `interpolate` | bool | `true` | true (default): a client that does not own it moves it smoothly between the states it received, a little behind the server. false: it takes each state as it arrives. |
| `onOwnerLeft` | enum: keep \| despawn | `"keep"` | What the server does with it when its owner leaves for good (not while a lost connection may still come back): keep (default; it stays and becomes the server's, owner 0) or despawn (destroyed). |
| `predict` | bool | `false` | true: the machine of its owner runs this entity (its scripts and physics) without waiting for the server and is corrected when the server disagrees. For the character or vehicle a player controls, and what that spawns and the player must see at once; false (default) for everything else (docs/MULTIPLAYER.md, "Your own character without delay"). |
| `rewindHits` | bool | `false` | true: the server keeps where the colliders of this entity and of its children (hitboxes, bones) were for the last 0.4 s, and a raycast, shape cast or overlap made by a behaviour of another player's entity sees them where that player's machine drew them. For what players aim at; false (default) otherwise (docs/MULTIPLAYER.md, "Who judges a hit"). |
| `precision` | json | `{}` | Quantization steps by field, e.g. {"Transform.position": 0.01}; 0 = exact. Defaults: position and scale 1/512, rotation 360/65536 degrees, colors 1/255, other numbers exact. |

