# net

*Multiplayer: host, join, messages, the automatic sync, other players.*

Read [Multiplayer and networking](../network.md) first. Functions that connect or send need the player's
permission for your mod (`net.request`); without it they return `nil, "network use is not allowed ..."`.

## Fields

| Field | Type | Access | |
|---|---|---|---|
| `net.defaultPort` | `integer` | read | 27015 |

## Functions

### `net.allowed()` &rarr; `boolean`

Whether the player allowed your mod to use the network.

| Returns | |
|---|---|
| `boolean` |  |

### `net.request(reason?)` &rarr; `boolean`

Asks the player for permission (once; the answer is remembered and changeable in F1 → Network). `net_consent` tells the answer.

| Parameter | Type | |
|---|---|---|
| `reason` *(optional)* | `string` | shown to the player |

| Returns | |
|---|---|
| `boolean` | true when already allowed |

```lua
if not net.request("for co-op hunts") then print("waiting for the player") end
```

### `net.host(port?, name?, maxPlayers?)` &rarr; `boolean|nil`

Hosts a session.

| Parameter | Type | |
|---|---|---|
| `port` *(optional)* | `integer` | UDP port (default 27015) |
| `name` *(optional)* | `string` | your player name (default: the Network tab's) |
| `maxPlayers` *(optional)* | `integer` | default 8 |

| Returns | |
|---|---|
| `boolean` \| `nil` | true, or nil and an error |

### `net.join(address, port?, name?)` &rarr; `boolean|nil`

Joins a session. Asynchronous: `net_joined` for peer 0 means you are in; `net_left` for peer 0 carries the reason it failed.

| Parameter | Type | |
|---|---|---|
| `address` | `string` | IPv4 address or host name |
| `port` *(optional)* | `integer` | default 27015 |
| `name` *(optional)* | `string` | your player name |

| Returns | |
|---|---|
| `boolean` \| `nil` | true when the attempt started, or nil and an error |

### `net.leave()`

Leaves the session (the host ends it for everyone).

### `net.kick(peer, reason?)`

The host removes a player.

| Parameter | Type | |
|---|---|---|
| `peer` | `integer` |  |
| `reason` *(optional)* | `string` |  |

### `net.active()` &rarr; `boolean`

Hosting, joining or joined.

| Returns | |
|---|---|
| `boolean` |  |

### `net.connected()` &rarr; `boolean`

Hosting, or accepted by the host.

| Returns | |
|---|---|
| `boolean` |  |

### `net.isHost()` &rarr; `boolean`

Whether this game hosts.

| Returns | |
|---|---|
| `boolean` |  |

### `net.self()` &rarr; `integer`

Your player id.

| Returns | |
|---|---|
| `integer` | your id (0 = host), -1 outside a session |

### `net.name()` &rarr; `string`

Your player name.

| Returns | |
|---|---|
| `string` |  |

### `net.port()` &rarr; `integer`

The UDP port in use.

| Returns | |
|---|---|
| `integer` |  |

### `net.error()` &rarr; `string`

The last error.

| Returns | |
|---|---|
| `string` |  |

### `net.peers()` &rarr; `table`

Everyone in the session, you included.

| Returns | |
|---|---|
| `table` | a list of {id, name, ping, host, self} |

### `net.stats(peer?)` &rarr; `table`

Traffic statistics.

| Parameter | Type | |
|---|---|---|
| `peer` *(optional)* | `integer` | one player (default: all traffic) |

| Returns | |
|---|---|
| `table` | {ping, bytesSent, bytesReceived, packetsSent, packetsReceived, resends, sendRate, receiveRate} |

### `net.send(to, topic, data, reliable?)` &rarr; `boolean|nil`

Sends a message.

| Parameter | Type | |
|---|---|---|
| `to` | `integer` \| `nil` | a player id, nil = everyone else |
| `topic` | `string` | your message name, e.g. "mymod:score" |
| `data` | `any` | string, number, boolean or table (as JSON) |
| `reliable` *(optional)* | `boolean` | default true; false for small, frequent state |

| Returns | |
|---|---|
| `boolean` \| `nil` | true, or nil and an error |

```lua
net.send(nil, "arena:score", {red = 3, blue = 1})
```

### `net.on(topic, fn, priority?)` &rarr; `integer`

Listens for messages of one topic.

| Parameter | Type | |
|---|---|---|
| `topic` | `string` |  |
| `fn` | `function` | fn(e): e.from, e.topic, e.data, e.reliable |
| `priority` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` | listener id (events.off) |

```lua
net.on("arena:score", function(e) score = e.data end)
```

### `net.discover(port?)` &rarr; `boolean|nil`

Asks the local network for games (answers in net.lanGames a moment later).

| Parameter | Type | |
|---|---|---|
| `port` *(optional)* | `integer` | default 27015 |

| Returns | |
|---|---|
| `boolean` \| `nil` |  |

### `net.lanGames()` &rarr; `table`

Games found on the local network.

| Returns | |
|---|---|
| `table` | a list of {address, port, name, players, maxPlayers} |

### `net.sync(on?)` &rarr; `boolean`

The automatic sync of creatures, players and hits (switch it on in every game).

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` | whether the automatic sync is on |

### `net.syncSettings(settings?)` &rarr; `table`

Tunes the automatic sync.

| Parameter | Type | |
|---|---|---|
| `settings` *(optional)* | `table` | {rate, nearRadius, sweepSeconds, hits, hunters} |

| Returns | |
|---|---|
| `table` | the current settings |

### `net.huntRemotes(on?)` &rarr; `boolean`

Whether creatures notice and attack the other players too (default on).

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `net.mirroring()` &rarr; `boolean`

Whether this game shows the host's creatures.

| Returns | |
|---|---|
| `boolean` |  |

### `net.standIn(peer)` &rarr; `Creature|nil`

The figure of another player in your game.

| Parameter | Type | |
|---|---|---|
| `peer` | `integer` |  |

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `net.standInPeer(c)` &rarr; `integer|nil`

The player a figure stands for (nil: a normal creature).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `integer` \| `nil` |  |

### `net.remoteHunter(peer)` &rarr; `table|nil`

Another player's latest state.

| Parameter | Type | |
|---|---|---|
| `peer` | `integer` |  |

| Returns | |
|---|---|
| `table` \| `nil` | {x, y, z, yaw, pitch, weapon, health, inHunt, hidden} |

### `net.hostIndex(c)` &rarr; `integer|nil`

The creature's index in the host's game: the same number in every game.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `integer` \| `nil` |  |

### `net.creature(hostIndex)` &rarr; `Creature|nil`

This game's handle for the host's creature.

| Parameter | Type | |
|---|---|---|
| `hostIndex` | `integer` |  |

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `net.lastHitBy(c)` &rarr; `integer|nil`

Host: the player whose shot last hurt it.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `integer` \| `nil` |  |

### `net.packCreatures(filter?)` &rarr; `table`

Your own sync: the creatures' state.

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `table` | {huntableOnly, aliveOnly, radius} |

| Returns | |
|---|---|
| `table` | chunks (strings) to send |

### `net.applyCreatures(chunk)` &rarr; `integer`

Your own sync: follow the host's creatures.

| Parameter | Type | |
|---|---|---|
| `chunk` | `string` |  |

| Returns | |
|---|---|
| `integer` | creatures in it, -1 = not applicable |

### `net.packHunter()` &rarr; `string`

Your own sync: your hunter's state.

| Returns | |
|---|---|
| `string` |  |

### `net.applyHunter(peer, data)` &rarr; `boolean`

Your own sync: show a player's figure.

| Parameter | Type | |
|---|---|---|
| `peer` | `integer` |  |
| `data` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `net.packHit(c, damage, kill)` &rarr; `string`

Your own sync: a hit for the host.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `damage` | `number` |  |
| `kill` | `boolean` |  |

| Returns | |
|---|---|
| `string` |  |

### `net.applyHit(peer, data)` &rarr; `boolean`

Host: apply a player's hit.

| Parameter | Type | |
|---|---|---|
| `peer` | `integer` |  |
| `data` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

---
[All of the API](../README.md#lua-api-reference)
