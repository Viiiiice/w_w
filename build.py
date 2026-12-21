#!/usr/bin/env python3
"""Bundle src/ into one script at dist/w_w_v2.lua.

Every .lua/.luau file is a module named by its path ("Packages/Sense/Theme"); a folder's
init file is the folder. Modules load each other with require("Util/Services"), and
Roblox-style requires such as require(script.Parent.Theme) are resolved at build time,
so packages written for Rojo work unchanged. src/init.luau is the entry point.
Each build also writes dev/w_w_v2/, one ModuleScript per module, for rojo serve.

    python build.py            build once
    python build.py --watch    rebuild on every change
"""
import hashlib
import re
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
OUT = ROOT / "dist" / "w_w_v2.lua"
DEV = ROOT / "dev" / "w_w_v2"
ENTRY = "init"
BUILD = "Build"
EXTENSIONS = (".lua", ".luau")

HEADER = """-- w_w v2, bundled by build.py. Edit src/ instead.
local __load, __modules, __cache = require, {}, {}
local function require(name)
\tif typeof(name) ~= "string" then
\t\treturn __load(name)
\tend
\tlocal cached = __cache[name]
\tif cached ~= nil then
\t\treturn cached
\tend
\tlocal loader = __modules[name]
\tif not loader then
\t\terror("module not found: " .. name, 2)
\tend
\tlocal result = loader()
\tif result == nil then
\t\tresult = true
\tend
\t__cache[name] = result
\treturn result
end
"""

DEV_HEADER = """local __load, __cache = require, {}
local function require(name)
\tif typeof(name) ~= "string" then
\t\treturn __load(name)
\tend

\tlocal cached = __cache[name]
\tif cached ~= nil then
\t\treturn cached
\tend

\tlocal node = script
\tfor part in string.gmatch(name, "[^/]+") do
\t\tnode = node:FindFirstChild(part)
\t\tif not node then
\t\t\terror("module not found: " .. name, 2)
\t\tend
\tend

\tlocal result = __load(node)(require)
\tif result == nil then
\t\tresult = true
\tend

\t__cache[name] = result
\treturn result
end
"""

SCRIPT_PATH = r"script(?:\.\w+)*"
ALIAS = re.compile(r"^(\s*local\s+(\w+)\s*=\s*)(" + SCRIPT_PATH + r")(\s*)$", re.M)
REQUIRE = re.compile(r"require\(\s*([A-Za-z_]\w*(?:\.\w+)*)\s*\)")
LONG_OPEN = re.compile(r"\[(=*)\[")


def sources():
    return sorted(p for p in SRC.rglob("*") if p.suffix in EXTENSIONS)


def module_name(path: Path) -> str:
    name = path.relative_to(SRC).with_suffix("").as_posix()
    if name == "init":
        return name
    if name.endswith("/init"):
        name = name[: -len("/init")]
    return name


def resolve(expr: str, name: str, path: Path, aliases: dict) -> str:
    head, *rest = expr.split(".")
    if head in aliases:
        base = list(aliases[head])
    elif head == "script":
        base = name.split("/")
    else:
        return None
    for part in rest:
        if part == "Parent":
            if not base:
                raise ValueError(f"{path}: {expr} goes above src/")
            base.pop()
        else:
            base.append(part)
    return "/".join(base)


def transform(body: str, name: str, path: Path, known: set) -> str:
    aliases = {}

    def alias(match):
        target = resolve(match.group(3), name, path, aliases)
        aliases[match.group(2)] = target.split("/") if target else []
        return f'{match.group(1)}"{target}"{match.group(4)}'

    body = ALIAS.sub(alias, body)

    def req(match):
        target = resolve(match.group(1), name, path, aliases)
        if target is None:
            return match.group(0)
        if target not in known:
            raise ValueError(f"{path.relative_to(ROOT)}: {match.group(1)} -> {target} not found")
        return f'require("{target}")'

    return REQUIRE.sub(req, body)


def indent(body: str) -> str:
    lines, close = [], None
    for line in body.split("\n"):
        lines.append(line if close or not line else "\t" + line)
        pos = 0
        while True:
            if close:
                end = line.find(close, pos)
                if end < 0:
                    break
                pos, close = end + len(close), None
            else:
                match = LONG_OPEN.search(line, pos)
                if not match:
                    break
                pos, close = match.end(), "]" + match.group(1) + "]"
    return "\n".join(lines)


def write_dev(files, names, bodies) -> None:
    wanted = {}
    for path, name, body in zip(files, names, bodies):
        body = indent(body.rstrip("\n"))
        if name == ENTRY:
            wanted[DEV / "init.client.luau"] = f"{DEV_HEADER}\ndo\n{body}\nend\n"
        else:
            wanted[DEV / path.relative_to(SRC).with_suffix(".luau")] = f"return function(require)\n{body}\nend\n"

    for target, text in wanted.items():
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists() or target.read_text(encoding="utf-8") != text:
            target.write_text(text, encoding="utf-8")

    for old in sorted(DEV.rglob("*"), reverse=True):
        if old.is_file() and old not in wanted:
            old.unlink()
        elif old.is_dir() and not any(old.iterdir()):
            old.rmdir()


def build() -> None:
    files = sources()
    names = [module_name(f) for f in files]
    if ENTRY not in names:
        sys.exit(f"missing entry point src/{ENTRY}.luau")
    if BUILD in names:
        sys.exit(f"src/{BUILD}.luau is generated by build.py, remove it")
    known = set(names) | {BUILD}
    bodies = [transform(p.read_text(encoding="utf-8").rstrip(), n, p, known) for p, n in zip(files, names)]

    digest = hashlib.sha1()
    for path in files:
        digest.update(path.relative_to(SRC).as_posix().encode() + b"\0" + path.read_bytes())
    build_id = digest.hexdigest()[:7]
    files = files + [SRC / f"{BUILD}.luau"]
    names = names + [BUILD]
    bodies = bodies + [f'return {{\n\tId = "{build_id}"\n}}']

    parts = [HEADER.replace("-- w_w v2,", f"-- w_w v2 build {build_id},", 1)]
    entry = None
    for name, body in zip(names, bodies):
        if name == ENTRY:
            entry = body
            continue
        parts.append(f'\n__modules["{name}"] = function()\n{body}\nend\n')
    parts.append(f"\ndo\n{entry}\nend\n")

    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text("".join(parts), encoding="utf-8")
    write_dev(files, names, bodies)
    print(f"built {OUT.relative_to(ROOT)} and {DEV.relative_to(ROOT)} from {len(files) - 1} files, build {build_id}")


def snapshot():
    return {p: p.stat().st_mtime for p in sources()}


if __name__ == "__main__":
    build()
    if "--watch" in sys.argv:
        print("watching src/ (ctrl+c to stop)")
        last = snapshot()
        while True:
            time.sleep(0.5)
            now = snapshot()
            if now != last:
                last = now
                try:
                    build()
                except Exception as exc:
                    print("build failed:", exc)
