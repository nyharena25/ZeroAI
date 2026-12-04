# `zeroai-app` Planned D-Bus Interface (`org.zeroos.zeroai.App1`)

> Status: Planned in design (`zeroai-app.md` section 4, `AG-291`). Not yet wired in Phase A1 UI-only build.

## Bus details

- **Bus:** Session D-Bus (`owner` UID only)
- **Service name:** `org.zeroos.zeroai.App1`
- **Object path:** `/org/zeroos/zeroai/App1`
- **Interface:** `org.zeroos.zeroai.App1`

## Planned methods

| Method | Signature | Description |
|---|---|---|
| `Toggle` | `() -> ()` | Shows or hides the single-instance `zeroai-app` window (`Meta+6`, `org.zeroos.zeroai` bar pill) |
| `ShowMode` | `(s mode) -> ()` | Brings `zeroai-app` to front and switches to `chat`, `code`, `studio`, `browser`, or `talk` |
| `Quit` | `() -> ()` | Exits the application cleanly |

## Introspection XML (planned)

```xml
<!DOCTYPE node PUBLIC "-//freedesktop//DTD D-BUS Object Introspection 1.0//EN"
  "http://www.freedesktop.org/standards/dbus/1.0/introspect.dtd">
<node>
  <interface name="org.zeroos.zeroai.App1">
    <method name="Toggle"/>
    <method name="ShowMode">
      <arg name="mode" type="s" direction="in"/>
    </method>
    <method name="Quit"/>
  </interface>
</node>
```
