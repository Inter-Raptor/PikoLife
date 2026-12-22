"""Private family snapshots. One store for each edition, only for approved HA users."""
import asyncio
import json
import re
import voluptuous as vol
from homeassistant.components import websocket_api as ws
from homeassistant.helpers.storage import Store

DOMAIN = "puiko"
CONFIG_SCHEMA = vol.Schema({
    DOMAIN: vol.Any(None, {vol.Optional("users", default=[]): [str]})
}, extra=vol.ALLOW_EXTRA)
EDITIONS = ("classic", "plus")


def validate(edition, key, value):
    prefix = "classique" if edition == "classic" else "puiko"
    if not (edition == "classic" and key == "piko-v1") and not re.fullmatch(
        prefix + r"\.(guard|(?:info|pet|net|mail)\.[a-zA-Z0-9-]{1,48})", key
    ):
        raise ValueError("key")
    if edition == "classic" and (".net." in key or ".mail." in key):
        raise ValueError("classic")
    if value is None:
        return
    if not isinstance(value, str) or len(value) > 400000:
        raise ValueError("size")
    obj = json.loads(value)
    if ".net." in key and obj["url"] != "https://round-block-46c7.vivien-jardot.workers.dev":
        raise ValueError("server")


async def async_setup(hass, config):
    users = set((config.get(DOMAIN) or {}).get("users", []))
    stores = {e: Store(hass, 1, "puiko." + e, private=True) for e in EDITIONS}
    locks = {e: asyncio.Lock() for e in EDITIONS}
    state = {e: (await s.async_load()) or {"rev": 0, "data": {}, "versions": {}}
             for e, s in stores.items()}

    @ws.websocket_command({
        vol.Required("type"): "puiko/family",
        vol.Required("edition"): vol.In(EDITIONS),
        vol.Optional("revision", default=-1): int,
        vol.Optional("changes"): {str: vol.Any(str, None)},
    })
    @ws.async_response
    async def family(hass, connection, msg):
        user = connection.user
        mid = msg["id"]
        if not user.is_admin and user.id not in users:
            return connection.send_error(mid, "unauthorized", "Accès famille non autorisé")
        edition, rev = msg["edition"], msg["revision"]
        async with locks[edition]:
            old = state[edition]
            delta = msg.get("changes")
            if delta:
                if rev < 0 or rev > old["rev"] or any(
                    old["versions"].get(k, 0) > rev and old["data"].get(k) != v
                    for k, v in delta.items()
                ):
                    return connection.send_error(mid, "conflict", "Partie modifiée sur un autre écran")
                new = {"rev": old["rev"] + 1, "data": dict(old["data"]),
                       "versions": dict(old["versions"])}
                try:
                    for k, v in delta.items():
                        validate(edition, k, v)
                        new["versions"][k] = new["rev"]
                        if v is None:
                            new["data"].pop(k, None)
                        else:
                            new["data"][k] = v
                    if len(json.dumps(new).encode()) > 1800000:
                        raise ValueError("family size")
                except (ValueError, KeyError, TypeError, RecursionError):
                    return connection.send_error(mid, "invalid", "Données invalides ou famille trop grande")
                await stores[edition].async_save(new)
                state[edition] = new
            snap = state[edition]
            reply = {"rev": snap["rev"]}
            if rev != snap["rev"]:
                reply["data"] = snap["data"]
            connection.send_result(mid, reply)

    ws.async_register_command(hass, family)
    return True
