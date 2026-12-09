#!/usr/bin/env python3
"""Imports a recipe from Erica Sadun's iPhone 3.0 Developer's Cookbook
(github.com/erica/iphone-3.0-cookbook-, BSD licence) as a conformance app.

Usage: scripts/import-cookbook.py COOKBOOK_CHECKOUT "C11-Tables/01-Basic Table" cookbook-c11-01-basic-table
       scripts/import-cookbook.py COOKBOOK_CHECKOUT --all

--all imports every recipe in scripts/cookbook/recipes.txt, which pins the
cookbook's commit.

The recipe is copied as it is, Xcode 3 (archive format) xibs included,
which today's Xcode no longer opens but banane compiles; app.json records
the Xcode the recipes were made with ("xcode": "3.1"). The changes are what building against
today's SDK for iOS 27 needs:

- CookbookSceneDelegate.m is added: apps built with the iOS 27 SDK must
  adopt scenes, so on iOS 13 and later it moves the window the recipe's app
  delegate made into the window scene (its +load records each window shown
  before the scene exists, which iOS 27 leaves out of UIApplication.windows).
  Info.plist names it in a scene manifest. Before iOS 13 UIKit never loads it;
- the project builds against the current SDK (SDKROOT iphoneos, not
  iphoneos2.0) for the standard architectures, without Erica's signing
  identity, and gets a shared scheme;
- the bundle identifier is dev.pommelabs.conformance.<app name>;
- app.json says "simulator": false for recipes whose code refuses to compile
  for the simulator (Apple's KeychainItemWrapper);
- recipes in SILENCED have their music (commercial recordings from the 1920s
  and 30s, not all of them in the public domain) replaced by a second of
  silence under the same names, so the app still bundles and finds them.

The recipe's code is left alone: it is written for iPhone OS 3, with
manual retain and release.
"""
import os
import plistlib
import re
import shutil
import subprocess
import sys

scripts = os.path.dirname(os.path.abspath(__file__))
if sys.argv[2:] == ["--all"]:
    for line in open(os.path.join(scripts, "cookbook", "recipes.txt")):
        if line.strip() and not line.startswith("#"):
            name, recipe = line.rstrip("\n").split("|")
            subprocess.run([sys.executable, __file__, sys.argv[1], recipe, name], check=True)
    sys.exit(0)
cookbook, recipe, name = sys.argv[1:4]
src = os.path.join(cookbook, recipe)
dest = os.path.join(scripts, "..", "apps", name)
if os.path.exists(dest):
    shutil.rmtree(dest)

skip = re.compile(r"(^|/)(build|\.DS_Store|.*\.mode1v3|.*\.mode2v3|.*\.pbxuser|.*\.perspectivev3|xcuserdata)$")
for root, dirs, files in os.walk(src):
    rel = os.path.relpath(root, src)
    dirs[:] = [d for d in dirs if not skip.search(d)]
    for f in files:
        if skip.search(f):
            continue
        out = os.path.normpath(os.path.join(dest, rel, f))
        os.makedirs(os.path.dirname(out), exist_ok=True)
        shutil.copyfile(os.path.join(root, f), out)

SILENCED = {"C15-Media/01-Play Audio"}
if recipe in SILENCED:
    # 38 MPEG-1 Layer III frames (128 kbit/s, 44.1 kHz, mono) with all-zero
    # side information and main data: about a second of silence.
    frame = bytes([0xFF, 0xFB, 0x90, 0xC4]) + bytes(417 - 4)
    for root, _, files in os.walk(dest):
        for f in files:
            if f.endswith(".mp3"):
                with open(os.path.join(root, f), "wb") as out:
                    out.write(frame * 38)

projects = [d for d in os.listdir(dest) if d.endswith(".xcodeproj")]
assert len(projects) == 1, projects
project = projects[0]
pbx_path = os.path.join(dest, project, "project.pbxproj")
pbx = open(pbx_path, encoding="utf-8").read()

targets = re.findall(r"\t\t(\w{24}) /\* ([^\n]+?) \*/ = \{\n\t\t\tisa = PBXNativeTarget;(.*?)\n\t\t\};", pbx, re.S)
assert len(targets) == 1, [t[1] for t in targets]
target_id, target_name, target_body = targets[0]
product_name = re.search(r"productReference = \w+ /\* (.+?)\.app \*/", target_body).group(1)

file_ref, build_file = "CB5CE0E0000000000000000A", "CB5CE0E0000000000000000B"
pbx = pbx.replace("/* Begin PBXFileReference section */\n",
                  "/* Begin PBXFileReference section */\n"
                  f"\t\t{file_ref} /* CookbookSceneDelegate.m */ = {{isa = PBXFileReference; fileEncoding = 4; "
                  "lastKnownFileType = sourcecode.c.objc; path = CookbookSceneDelegate.m; sourceTree = \"<group>\"; };\n", 1)
pbx = pbx.replace("/* Begin PBXBuildFile section */\n",
                  "/* Begin PBXBuildFile section */\n"
                  f"\t\t{build_file} /* CookbookSceneDelegate.m in Sources */ = {{isa = PBXBuildFile; fileRef = {file_ref} /* CookbookSceneDelegate.m */; }};\n", 1)
sources = re.search(r"isa = PBXSourcesBuildPhase;.*?files = \(\n", pbx, re.S)
pbx = pbx[:sources.end()] + f"\t\t\t\t{build_file} /* CookbookSceneDelegate.m in Sources */,\n" + pbx[sources.end():]
main_group = re.search(r"mainGroup = (\w{24})", pbx).group(1)
group = re.search(rf"\t\t{main_group} /\*.*?\*/ = \{{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \(\n", pbx)
pbx = pbx[:group.end()] + f"\t\t\t\t{file_ref} /* CookbookSceneDelegate.m */,\n" + pbx[group.end():]

pbx = re.sub(r"SDKROOT = [\w.]+;", "SDKROOT = iphoneos;", pbx)
pbx = re.sub(r"\n\t*ARCHS = [^;]*;", "", pbx)
pbx = re.sub(r'\n\t*"?CODE_SIGN_IDENTITY(\[[^\]]*\])?"? = [^;]*;', "", pbx)
pbx = re.sub(r'\n\t*"?PROVISIONING_PROFILE(\[[^\]]*\])?"? = [^;]*;', "", pbx)
open(pbx_path, "w", encoding="utf-8").write(pbx)

shutil.copyfile(os.path.join(scripts, "cookbook", "CookbookSceneDelegate.m"),
                os.path.join(dest, "CookbookSceneDelegate.m"))

info_rel = re.search(r"INFOPLIST_FILE = \"?([^\";]+)\"?;", pbx).group(1)
info_path = os.path.join(dest, info_rel)
with open(info_path, "rb") as f:
    info = plistlib.load(f)
info["CFBundleIdentifier"] = f"dev.pommelabs.conformance.{name}"
info["UIApplicationSceneManifest"] = {
    "UIApplicationSupportsMultipleScenes": False,
    "UISceneConfigurations": {"UIWindowSceneSessionRoleApplication": [{
        "UISceneConfigurationName": "Default Configuration",
        "UISceneDelegateClassName": "CookbookSceneDelegate",
    }]},
}
with open(info_path, "wb") as f:
    plistlib.dump(info, f)

scheme_dir = os.path.join(dest, project, "xcshareddata", "xcschemes")
os.makedirs(scheme_dir)
container = f"container:{project}"
open(os.path.join(scheme_dir, f"{product_name}.xcscheme"), "w").write(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{target_id}"
               BuildableName = "{product_name}.app"
               BlueprintName = "{target_name}"
               ReferencedContainer = "{container}">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <LaunchAction
      buildConfiguration = "Debug"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES"
      allowLocationSimulation = "YES">
   </LaunchAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
''')
import glob
import json
# Expect a nib for each xib the project builds; some recipes ship a xib the
# project never lists (12-10's TestBedViewController.xib).
pbxproj = "".join(open(p).read() for p in glob.glob(os.path.join(dest, "*.xcodeproj", "project.pbxproj")))
nibs = sorted(os.path.splitext(f)[0] + ".nib" for f in os.listdir(dest)
              if f.endswith(".xib") and f"{f} in Resources" in pbxproj)
# Core Data models compile to <name>.mom beside them.
nibs += sorted(os.path.splitext(f)[0] + ".mom" for f in os.listdir(dest)
               if f.endswith(".xcdatamodel") and f"{f} in Sources" in pbxproj)
chapter, title = recipe.split("/")
app = {
    "name": name,
    "description": f"Recipe {chapter.split('-')[0][1:]}-{title} from Erica Sadun's iPhone 3.0 Developer's Cookbook "
                   "(BSD licence), imported by scripts/import-cookbook.py: Objective-C for iPhone OS 3 with manual "
                   "retain and release, and Xcode 3 xibs. The ios3-armv6-armv7 variant builds it for the first iPhones.",
    "kind": "objc",
    "xcode": "3.1",
    "project": project,
    "scheme": product_name,
    "variants": [{"name": "ios3-armv6-armv7", "archs": ["armv6", "armv7"], "deployment_target": "3.1"}],
    "expect": {
        "bundle_identifier": f"dev.pommelabs.conformance.{name}",
        "executable": product_name,
        "files": [product_name, "Info.plist", "PkgInfo", *nibs, "_CodeSignature/CodeResources"],
    },
}
# Apple's KeychainItemWrapper refuses to compile for the simulator
# (#error "This sample is designed to run on a device").
for root, _, files in os.walk(dest):
    for f in files:
        if f.endswith((".m", ".h")) and "designed to run on a device, not in the simulator" in open(
                os.path.join(root, f), encoding="utf-8", errors="replace").read():
            app["simulator"] = False
if os.path.exists(os.path.join(dest, "app.json")):
    sys.exit("the recipe has its own app.json")
with open(os.path.join(dest, "app.json"), "w") as f:
    json.dump(app, f, indent=2)
    f.write("\n")
print(f"{name}: {project}, scheme {product_name}")
