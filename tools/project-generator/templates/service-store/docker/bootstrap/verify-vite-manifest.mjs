import fs from "node:fs";
import path from "node:path";

const [manifestPath, publicBaseUrl, policy = "any"] = process.argv.slice(2);

const allowedPolicies = new Set([
    "any",
    "javascript",
    "javascript-and-css",
]);

if (!manifestPath) {
    console.error("Manifest path is required.");
    process.exit(2);
}

if (!allowedPolicies.has(policy)) {
    console.error(`Unsupported manifest policy: ${policy}`);
    process.exit(3);
}

if (!fs.existsSync(manifestPath)) {
    console.error(`Missing Vite manifest: ${manifestPath}`);
    process.exit(4);
}

let manifest;

try {
    manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
} catch (error) {
    console.error(`Invalid Vite manifest ${manifestPath}: ${error.message}`);
    process.exit(5);
}

const entries = Object.values(manifest);

if (entries.length === 0) {
    console.error(`Empty Vite manifest: ${manifestPath}`);
    process.exit(6);
}

const manifestDirectory = path.dirname(manifestPath);
const assets = new Set();

for (const entry of entries) {
    if (entry.file) {
        assets.add(entry.file);
    }

    for (const cssFile of entry.css ?? []) {
        assets.add(cssFile);
    }

    for (const assetFile of entry.assets ?? []) {
        assets.add(assetFile);
    }
}

if (assets.size === 0) {
    console.error(`Manifest does not declare assets: ${manifestPath}`);
    process.exit(7);
}

const hasJavaScript = [...assets].some((asset) => asset.endsWith(".js"));
const hasStylesheet = [...assets].some((asset) => asset.endsWith(".css"));

if (policy === "javascript" && !hasJavaScript) {
    console.error(
        `Manifest must contain JavaScript assets: ${manifestPath}`,
    );
    process.exit(8);
}

if (
    policy === "javascript-and-css"
    && (!hasJavaScript || !hasStylesheet)
) {
    console.error(
        `Manifest must contain JavaScript and CSS assets: ${manifestPath}`,
    );
    process.exit(9);
}

for (const asset of assets) {
    const localPath = path.join(manifestDirectory, asset);

    if (!fs.existsSync(localPath) || fs.statSync(localPath).size === 0) {
        console.error(`Missing or empty Vite asset: ${localPath}`);
        process.exit(10);
    }
}

if (publicBaseUrl) {
    for (const asset of assets) {
        const assetUrl = new URL(
            asset,
            `${publicBaseUrl.replace(/\/$/, "")}/`,
        );

        const response = await fetch(assetUrl, {
            redirect: "follow",
        });

        if (!response.ok) {
            console.error(
                `Vite asset returned HTTP ${response.status}: ${assetUrl}`,
            );
            process.exit(11);
        }
    }
}

console.log(
    `Verified ${assets.size} Vite assets from ${manifestPath} with policy ${policy}`,
);
