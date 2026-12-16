import json
import os
import subprocess
import sys
import tempfile
from urllib.parse import unquote, urlparse
from urllib.request import url2pathname

sass, input_file, output, depfile, *options = sys.argv[1:]

# Fallback (empty) variable files, searched after any user-provided load path
stubs = os.path.join(os.path.dirname(os.path.abspath(__file__)), "stubs")

# Sass cannot emit a dependency list, but the source map lists every file
# that was loaded, so use it to generate the depfile for meson.
with tempfile.TemporaryDirectory() as tmp:
    map_file = os.path.join(tmp, "out.css.map")
    subprocess.run(
        [
            sass, "--quiet-deps", "--no-charset", "--no-source-map",
            "--silence-deprecation=import,global-builtin,slash-div,color-functions,if-function",
            *options, "--load-path=" + stubs,
            input_file, output,
        ],
        check=True,
    )
    subprocess.run(
        [
            sass, "--quiet", *options, "--load-path=" + stubs,
            "--source-map", "--no-embed-source-map",
            input_file, os.path.join(tmp, "out.css"),
        ],
        check=True,
    )
    with open(map_file, encoding="utf-8") as f:
        sources = json.load(f)["sources"]

deps = []
for source in sources:
    parsed = urlparse(source)
    path = url2pathname(unquote(parsed.path)) if parsed.scheme == "file" else source
    if os.path.isfile(path):
        deps.append(path.replace(" ", "\\ "))

with open(depfile, "w", encoding="utf-8") as f:
    f.write(output + ": " + " ".join(deps) + "\n")
