"""Inspect reachable Mach-O images and their defined Objective-C plugin classes."""
import re
import subprocess
from pathlib import Path


def tool(*args):
    return subprocess.check_output(["xcrun", *args], text=True)


def runtime_path(name, loader, app):
    prefix, _, rest = name.partition("/")
    if prefix == "@loader_path":
        return loader.parent / rest
    if prefix == "@executable_path":
        return app / rest
    if name.startswith("/"):
        return Path(name)
    raise ValueError(f"Unexpected runtime path {name} in {loader.name}")


def resolve(name, loader, app, rpaths, sdk_root):
    paths = ([directory / name.removeprefix("@rpath/") for directory in rpaths]
             if name.startswith("@rpath/") else [runtime_path(name, loader, app)])
    for path in paths:
        if str(path).startswith(("/usr/lib/", "/System/Library/")):
            # SDK stubs describe OS-provided dyld cache entries. A system search
            # directory alone does not establish that a particular image exists.
            sdk_path = sdk_root / path.relative_to("/")
            if any(candidate.is_file() for candidate in (sdk_path, sdk_path.with_suffix(".tbd"))):
                return None
            continue
        if path.is_file() and path.resolve().is_relative_to(app.resolve()):
            return path.resolve()
    raise ValueError(f"{loader.name} cannot resolve {name} using {rpaths}")


def class_name(symbol):
    # Swift class exports use the length-prefixed ObjC runtime name.
    if symbol.startswith("_TtC"):
        rest = symbol[4:]
        for _ in range(2):
            match = re.match(r"(\d+)", rest)
            if not match:
                return None
            start = match.end()
            size = int(match[0])
            name, rest = rest[start:start + size], rest[start + size:]
        return name if not rest else None
    return symbol


def objc_classes(image, arch):
    names = tool("nm", "-arch", arch, "-jU", str(image)).splitlines()
    return {class_name(name.removeprefix("_OBJC_CLASS_$_")) for name in names
            if name.startswith("_OBJC_CLASS_$_")}


def stripped_objc_classes(image, arch):
    # Release links may strip symbol-table names. Read definitions in the actual class list.
    dump = tool("otool", "-arch", arch, "-ov", str(image))
    names = set()
    for section in dump.split("Contents of "):
        if "__objc_classlist) section" not in section.partition("\n")[0]:
            continue
        for name in re.findall(r"^\s*ivarLayout\s+[^\n]+\n\s*name\s+0x[0-9a-fA-F]+ (\S+)", section, re.M):
            names.add(class_name(name))
    return names


def walk_images(start, executable, arch, sdk_root, inherited_paths=()):
    app = executable.parent
    pending = [(start, inherited_paths)]
    reached = {}
    start_rpaths = ()
    while pending:
        image, inherited = pending.pop()
        if image in reached:
            continue
        if arch not in tool("lipo", "-archs", str(image)).split():
            raise ValueError(f"{image.name} has no {arch} slice")
        commands = tool("otool", "-arch", arch, "-l", str(image))
        if not re.search(r"^\s*cmd LC_", commands, re.M):
            raise ValueError(f"{image.name} has no load commands for {arch}")
        own_paths = re.findall(r"cmd LC_RPATH\s+cmdsize \d+\s+path (.+?) \(offset", commands)
        rpaths = tuple(dict.fromkeys([*(runtime_path(p, image, app) for p in own_paths), *inherited]))
        if image == start:
            start_rpaths = rpaths
        refs = re.findall(r"cmd LC_(?:LOAD|LOAD_WEAK|REEXPORT|LOAD_UPWARD|LAZY_LOAD)_DYLIB\s+cmdsize \d+\s+name (.+?) \(offset", commands)
        if image == executable and "sectname __debug_dylib" in commands:
            # The Xcode debug stub may open this image explicitly (outside of LC_LOAD_DYLIB).
            label = executable.name + ".debug.dylib"
            strings = tool("strings", "-arch", arch, str(image)).splitlines()
            if "@rpath/" + label in strings:
                refs.append("@rpath/" + label)
            elif label in strings:
                refs.append("@executable_path/" + label)
        details = {}
        for name in refs:
            dep = resolve(name, image, app, rpaths, sdk_root)
            details[name] = str(dep.relative_to(app)) if dep else "system"
            if dep:
                pending.append((dep, rpaths))
        reached[image] = details
    return reached, start_rpaths


def load_graph(executable, arch, registered, native_asset, sdk_root):
    executable = executable.resolve()
    app = executable.parent
    reached, root_rpaths = walk_images(executable, executable, arch, sdk_root)
    owners = {}
    for image in reached:
        for name in registered.intersection(objc_classes(image, arch)):
            owners[name] = str(image.relative_to(app))

    missing = registered - set(owners)
    if missing:
        for image in reached:
            if not missing:
                break
            for name in missing.intersection(stripped_objc_classes(image, arch)):
                owners[name] = str(image.relative_to(app))
                missing.remove(name)
    if missing:
        raise ValueError(f"{arch}: missing registered class definitions in loaded images: {sorted(missing)}")

    # Flutter loads native assets through its runtime bundle mapping.
    asset = resolve(native_asset, executable, app, root_rpaths, sdk_root)
    if not asset or not asset.is_file():
        raise ValueError(f"{arch}: missing native asset {native_asset}")
    asset_images, _ = walk_images(asset, executable, arch, sdk_root, root_rpaths)
    return {"loads": {str(k.relative_to(app)): v for k, v in reached.items()}, "classes": owners,
            "asset": str(asset.relative_to(app)),
            "asset_loads": {str(k.relative_to(app)): v for k, v in asset_images.items()}}
