import { $ } from "bun";

const [user, trueTone, autoBrightness] = Bun.argv.slice(2);
const plist =
  "/private/var/root/Library/Preferences/com.apple.CoreBrightness.plist";
const record = await $`/usr/bin/dscl . -read /Users/${user} GeneratedUID`
  .quiet()
  .nothrow();
const uuid = record.text().match(/^GeneratedUID: (\S+)/m)?.[1];

if (!uuid) {
  console.error(
    `warning: cannot resolve GeneratedUID for ${user}; skipping display preferences`,
  );
  process.exit(0);
}

function plistBuddy(command: string) {
  return $`/usr/libexec/PlistBuddy -c ${command} ${plist}`.quiet().nothrow();
}

async function setOrAdd(path: string, type: "bool" | "integer", value: string) {
  if ((await plistBuddy(`Print ${path}`)).exitCode === 0) {
    await plistBuddy(`Set ${path} ${value}`);
  } else {
    await plistBuddy(`Add ${path} ${type} ${value}`);
  }
}

const userKey = `:CBUser-${uuid}`;
if ((await plistBuddy(`Print ${userKey}`)).exitCode)
  await plistBuddy(`Add ${userKey} dict`);
await setOrAdd(`${userKey}:CBColorAdaptationEnabled`, "integer", trueTone);

const preferences = await plistBuddy("Print :DisplayPreferences").text();
const displayIds = Array.from(
  preferences.matchAll(/^[ \t]*(\S+)[ \t]+= Dict/gm),
  (match) => match[1],
).filter((id) => id !== "AutoBrightnessCurve");

for (const id of displayIds) {
  await setOrAdd(
    `:DisplayPreferences:${id}:AutoBrightnessEnable`,
    "bool",
    autoBrightness,
  );
}

if (!displayIds.length) {
  console.error(
    "warning: no CoreBrightness DisplayPreferences entries found for auto brightness",
  );
}
