const { copyFileSync, mkdirSync } = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "..");
const dist = path.join(root, "dist");

function buildHtml() {
    mkdirSync(dist, { recursive: true });
    copyFileSync(
        path.join(root, "assets", "index.html"),
        path.join(dist, "index.html")
    );
}

if (require.main === module) {
    buildHtml();
}

module.exports = { buildHtml };
