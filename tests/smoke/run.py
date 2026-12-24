#!/usr/bin/env python3
"""Gabungkan src/ dengan tiruan Roblox lalu jalankan. Pakai: python3 tests/smoke/run.py [path-ke-luau]"""
import os, re, subprocess, sys, tempfile
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HERE = os.path.join(ROOT, "tests", "smoke")
out = ["local M = (function()\n" + open(f"{HERE}/mock.luau").read() + "\nend)()\n", "local SOURCES = {}\n"]
for base, _, files in os.walk(f"{ROOT}/src"):
    for f in sorted(files):
        rel = os.path.relpath(f"{base}/{f}", f"{ROOT}/src")
        code = re.sub(r"^export type", "type", open(f"{base}/{f}").read(), flags=re.M)
        out.append(f'SOURCES["{rel}"] = function(script, require, game, Instance, Enum, UDim2, UDim, Vector2, Color3, warn, ColorSequence)\n{code}\nend\n')
out.append(open(f"{HERE}/scenario.luau").read())
if "--atlas" in sys.argv:
    sys.argv.remove("--atlas")
    out = [part.replace('atlas = "",', 'atlas = "rbxassetid://1",') for part in out]
with tempfile.TemporaryDirectory() as d:
    open(f"{d}/bundle.luau", "w").write("".join(out))
    luau = sys.argv[1] if len(sys.argv) > 1 else "luau"
    sys.exit(subprocess.run([luau, "bundle.luau"], cwd=d).returncode)
