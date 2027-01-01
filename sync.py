"""Generate the tap from immutable, versioned GitHub release metadata."""
import json
from pathlib import Path
import re
import sys

def version(value):
    return tuple(map(int,value.split(".")))

def update(release,output):
    tag=release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+",tag):
        raise ValueError("Expected a stable version")
    new=tag[1:]
    rendered=Path(__file__).with_name("pulse.rb.in").read_text().replace("@VERSION@",new)
    for arch,token in (("macos-arm64","@MAC@"),("linux-x86_64","@LINUX@")):
        matches=[a.get("digest") for a in release["assets"] if a["name"]==f"pulse-{new}-{arch}.tar.gz"]
        if len(matches)!=1 or not re.fullmatch(r"sha256:[0-9a-f]{64}",matches[0] or ""):
            raise ValueError("Missing or ambiguous digest: "+arch)
        rendered=rendered.replace(token,matches[0][7:])
    if output.exists():
        old=output.read_text()
        if rendered==old:
            return False
        current=re.search(r'^  version "([0-9.]+)"$',old,re.M)[1]
        if version(new)<=version(current):
            raise ValueError("Existing version cannot be replaced or downgraded")
    output.parent.mkdir(exist_ok=True)
    output.write_text(rendered)
    return True

if __name__=="__main__":
    changed=update(json.load(sys.stdin),Path("Formula/pulse.rb"))
    print("changed="+str(changed).lower())
