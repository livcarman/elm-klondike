const { watch } = require("node:fs");
const path = require("node:path");
const { buildHtml } = require("./build-html");

const root = path.resolve(__dirname, "..");
const input = path.join(root, "assets", "index.html");

let debounce = null;

function scheduleBuild() {
    clearTimeout(debounce);
    debounce = setTimeout(buildHtml, 100);
}

const watcher = watch(input, scheduleBuild);

process.on("SIGINT", shutdown);
process.on("SIGTERM", shutdown);

function shutdown() {
    watcher.close();
    process.exit(0);
}

buildHtml();
