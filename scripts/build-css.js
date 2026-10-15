const { spawnSync } = require("node:child_process");
const { mkdirSync, copyFileSync} = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "..");
const lightningcss = path.join(
    root,
    "node_modules",
    ".bin",
    process.platform === "win32" ? "lightningcss.cmd" : "lightningcss"
);

mkdirSync(path.join(root, "dist"), { recursive: true });

// Copy required texture asset
const dist = path.join(root, "dist");
copyFileSync(
    path.join(root, "assets", "felt.png"),
    path.join(dist, "felt.png")
);

const result = spawnSync(
    lightningcss,
    [
        "--bundle",
        "--minify",
        "--browserslist",
        "-o",
        "dist/styles.css",
        "assets/styles.css"
    ],
    {
        cwd: root,
        stdio: "inherit"
    }
);

if (result.error) {
    console.error(`Failed to start Lightning CSS: ${result.error.message}`);
    if (result.error.code === "ENOENT") {
        console.error("Install it with: npm install --save-dev lightningcss-cli");
    }
    process.exitCode = 1;
} else if (result.signal) {
    console.error(`Lightning CSS was terminated by signal ${result.signal}.`);
    process.exitCode = 1;
} else {
    process.exitCode = result.status ?? 1;
}
