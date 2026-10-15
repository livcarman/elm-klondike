const { spawn } = require("node:child_process");
const { watch } = require("node:fs");
const path = require("node:path");

const root = path.resolve(__dirname, "..");
const input = path.join(root, "assets", "styles.css");
const npm = process.platform === "win32" ? "npm.cmd" : "npm";

let buildProcess = null;
let rebuildQueued = false;
let debounce = null;

function runBuild() {
    if (buildProcess !== null) {
        rebuildQueued = true;
        return;
    }

    buildProcess = spawn(npm, ["run", "css:build"], {
        cwd: root,
        stdio: "inherit"
    });

    buildProcess.on("exit", (code) => {
        buildProcess = null;

        if (code !== 0) {
            console.error(`CSS build exited with code ${code}. Watching for the next change.`);
        }

        if (rebuildQueued) {
            rebuildQueued = false;
            runBuild();
        }
    });
}

function scheduleBuild() {
    clearTimeout(debounce);
    debounce = setTimeout(runBuild, 100);
}

const watcher = watch(input, scheduleBuild);

process.on("SIGINT", shutdown);
process.on("SIGTERM", shutdown);

function shutdown() {
    watcher.close();

    if (buildProcess !== null) {
        buildProcess.kill();
    }

    process.exit(0);
}

runBuild();
