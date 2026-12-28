// No content scripts or network access. Match only the selected absolute
// target path and recheck the browser's ID and start time before cancelling.
let port;
let generation = 0;
let requests = 0;

async function handle(message) {
    const rows = await chrome.downloads.search({state: "in_progress"});
    if (message.action === "list")
        return {items: rows.filter(d => !d.incognito && d.filename).map(d => ({
            id: d.id, started: d.startTime, target: d.filename,
            done: d.bytesReceived, total: d.totalBytes
        }))};
    const matches = rows.filter(d => !d.incognito && d.filename === message.target && d.id === message.id);
    if (matches.length !== 1)
        return {error: matches.length ? "ambiguous" : "missing"};
    const item = matches[0];
    if (message.action !== "cancel" || message.id !== item.id || message.started !== item.startTime)
        return {error: "changed"};
    await chrome.downloads.cancel(item.id);
    return {ok: true};
}

async function refresh() {
    const check = ++generation;
    const rows = await chrome.downloads.search({state: "in_progress"});
    if (generation !== check)
        return;
    if (requests) {
        setTimeout(refresh, 500);
        return;
    }
    if (!rows.some(d => !d.incognito)) {
        port?.disconnect();
        port = undefined;
        return;
    }
    if (port)
        return;
    const channel = chrome.runtime.connectNative("org.caelestia_notch.downloads");
    port = channel;
    channel.onDisconnect.addListener(() => {
        if (chrome.runtime.lastError)
            console.warn(chrome.runtime.lastError.message);
        if (port === channel)
            port = undefined;
    });
    channel.onMessage.addListener(async message => {
        ++requests;
        try {
            const result = await handle(message).catch(() => ({error: "failed"}));
            channel.postMessage(result);
        } finally {
            --requests;
            if (message.action === "cancel")
                setTimeout(refresh, 500);
        }
    });
}
chrome.downloads.onCreated.addListener(refresh);
chrome.downloads.onChanged.addListener(change => {
    if (change.state || change.filename)
        refresh();
});
chrome.runtime.onStartup.addListener(refresh);
chrome.runtime.onInstalled.addListener(refresh);
refresh();
