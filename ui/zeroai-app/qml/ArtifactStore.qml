import QtQuick

/**
 * The session's artifacts (version 2), shown in the Artifacts page and opened in the artifact
 * panel beside the chat, as in Claude. Today an artifact is a local file the owner opens
 * (text, Markdown, code or image); artifacts Zero writes arrive with its core (P2, P5).
 * Nothing here leaves the computer or is saved between runs.
 */
QtObject {
    id: store

    /** Controller instance, for reading text files. */
    required property var controller

    /** Artifacts: { url, name, kind ("markdown", "code", "text", "image"), text }. */
    property var items: []
    /** Index of the artifact open in the panel, or -1. */
    property int current: -1
    /** The open artifact, or null. */
    readonly property var open: current >= 0 && current < items.length ? items[current] : null

    /** Kind of a file from its name. */
    function kindOf(name) {
        const ext = name.indexOf(".") >= 0 ? name.split(".").pop().toLowerCase() : "";
        if (["png", "jpg", "jpeg", "webp", "gif", "svg"].indexOf(ext) >= 0) return "image";
        if (["md", "markdown"].indexOf(ext) >= 0) return "markdown";
        if (["rs", "qml", "js", "ts", "py", "c", "h", "cpp", "go", "sh", "json", "toml", "yaml", "yml", "html", "css", "xml"].indexOf(ext) >= 0) return "code";
        return "text";
    }

    /** Adds a local file (file:// URL) and opens it; returns false when it cannot be read. */
    function addFile(url) {
        const u = String(url);
        const existing = store.items.findIndex(a => a.url === u);
        if (existing >= 0) { store.current = existing; return true; }
        const name = decodeURIComponent(u.split("/").pop());
        const kind = store.kindOf(name);
        const text = kind === "image" ? "" : String(store.controller.read_text_file(u));
        if (kind !== "image" && text.length === 0) return false;
        store.items = store.items.concat([{ url: u, name: name, kind: kind, text: text }]);
        store.current = store.items.length - 1;
        return true;
    }

    /** Removes an artifact from the session (the file itself is untouched). */
    function remove(index) {
        const list = store.items.slice();
        list.splice(index, 1);
        if (store.current === index) store.current = -1;
        else if (store.current > index) store.current -= 1;
        store.items = list;
    }
}
