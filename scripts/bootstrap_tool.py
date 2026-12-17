#!/usr/bin/env python3
"""Helpers for scripts/bootstrap.sh. Not the command agents run."""

import hashlib
import json
import re
import sys
import urllib.parse
from pathlib import Path

SLUG_RE = re.compile(r"^[a-z][a-z0-9]*(-[a-z0-9]+)+$")
CHANNEL_RE = re.compile(r"^[a-z][a-z0-9-]*$")


def require_slug(slug: str) -> str:
    if not SLUG_RE.fullmatch(slug):
        raise SystemExit(
            "slug must be kebab-case <app>-<agent-name>, like grocery-list-cursor. "
            "No spaces, capitals, or underscores. Repo names cannot contain spaces."
        )
    return slug


def require_channel(channel: str) -> str:
    if channel == "production":
        raise SystemExit("refusing channel production. The fast path publishes to preview.")
    if not CHANNEL_RE.fullmatch(channel):
        raise SystemExit("channel must be lowercase, like preview")
    return channel


def display_name(slug: str) -> str:
    return " ".join(part.capitalize() for part in slug.split("-"))


def bundle_id(slug: str) -> str:
    return "com.example." + ".".join(slug.split("-"))


def expo_go_link(project_id: str, runtime: str, channel: str) -> str:
    """Channel link. No update-group id, so a later open loads the latest publish."""
    query = urllib.parse.urlencode(
        {"runtime-version": runtime, "channel-name": channel}
    )
    return f"exp://u.expo.dev/{project_id}?{query}"


def channel_page(owner: str, slug: str, channel: str) -> str:
    owner_q = urllib.parse.quote(owner, safe="")
    slug_q = urllib.parse.quote(slug, safe="")
    channel_q = urllib.parse.quote(channel, safe="")
    return f"https://expo.dev/accounts/{owner_q}/projects/{slug_q}/channels/{channel_q}"


def source_hash(expo_dir: str) -> str:
    root = Path(expo_dir)
    skip = {"node_modules", ".expo", "dist", "web-build", ".mobile-stack"}
    digest = hashlib.sha256()
    files = []
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        if any(part in skip for part in path.relative_to(root).parts):
            continue
        files.append(path)
    for path in sorted(files):
        rel = path.relative_to(root).as_posix()
        digest.update(rel.encode())
        digest.update(b"\0")
        digest.update(path.read_bytes())
        digest.update(b"\0")
    return digest.hexdigest()


def last_json(text: str):
    """The longest JSON value in mixed command output, so nested objects lose to the document."""
    decoder = json.JSONDecoder()
    found = None
    best = -1
    for index, char in enumerate(text):
        if char not in "{[":
            continue
        try:
            value, end = decoder.raw_decode(text[index:])
        except json.JSONDecodeError:
            continue
        if end > best:
            found = value
            best = end
    if found is None:
        raise SystemExit("no JSON in command output")
    return found


def runtime_from_update(text: str) -> str:
    value = last_json(text)
    if isinstance(value, list) and value:
        return str(value[0].get("runtimeVersion") or "")
    if isinstance(value, dict):
        return str(value.get("runtimeVersion") or "")
    return ""


def workflow_id_url(text: str) -> tuple[str, str]:
    value = last_json(text)
    if not isinstance(value, dict):
        return "", ""
    return str(value.get("id") or ""), str(value.get("url") or "")


def find_appdrop_url(value) -> str:
    found: list[str] = []

    def take(text: str) -> None:
        for match in re.findall(r"https://appdrop\.app/\S+", text):
            url = match.rstrip(").,]}>\"'")
            if "/manage" not in url:
                found.append(url)

    def walk(node) -> None:
        if isinstance(node, str):
            take(node)
        elif isinstance(node, dict):
            for item in node.values():
                walk(item)
        elif isinstance(node, list):
            for item in node:
                walk(item)

    walk(value)
    return found[0] if found else ""


def owner_from_fullname(text: str) -> str:
    match = re.search(r"@([A-Za-z0-9._-]+)/", text)
    return match.group(1) if match else ""


def ensure_config(path: str, channel: str) -> None:
    """Keep runtime and channel aligned so a reload hits the same update stream."""
    app_path = Path(path)
    data = json.loads(app_path.read_text())
    expo = data.setdefault("expo", {})
    expo["runtimeVersion"] = {"policy": "appVersion"}
    updates = expo.setdefault("updates", {})
    updates["checkAutomatically"] = "ON_LOAD"
    headers = updates.setdefault("requestHeaders", {})
    headers["expo-channel-name"] = channel
    app_path.write_text(json.dumps(data, indent=2) + "\n")


def read_config(path: str) -> dict:
    expo = json.loads(Path(path).read_text()).get("expo", {})
    extra = expo.get("extra") or {}
    eas = extra.get("eas") or {}
    updates = expo.get("updates") or {}
    return {
        "version": expo.get("version") or "1.0.0",
        "projectId": eas.get("projectId") or "",
        "updatesUrl": updates.get("url") or "",
        "owner": expo.get("owner") or "",
        "slug": expo.get("slug") or "",
        "channelHeader": ((updates.get("requestHeaders") or {}).get("expo-channel-name") or ""),
    }


def load_state(path: str) -> dict:
    file = Path(path)
    if not file.exists():
        return {}
    return json.loads(file.read_text())


def merge_state(path: str, patch: dict) -> dict:
    file = Path(path)
    file.parent.mkdir(parents=True, exist_ok=True)
    state = load_state(path)
    state.update(patch)
    file.write_text(json.dumps(state, indent=2) + "\n")
    return state


def main(argv: list[str]) -> None:
    command = argv[1] if len(argv) > 1 else ""
    if command == "check-slug":
        slug = require_slug(argv[2])
        print(f"name: {display_name(slug)}")
        print(f"bundle: {bundle_id(slug)}")
        print(f"slug: {slug}")
    elif command == "names":
        slug = require_slug(argv[2])
        print(display_name(slug))
        print(bundle_id(slug))
    elif command == "link":
        project, runtime, channel = argv[2], argv[3], argv[4]
        print(expo_go_link(project, runtime, require_channel(channel)))
    elif command == "page":
        print(channel_page(argv[2], argv[3], require_channel(argv[4])))
    elif command == "hash":
        print(source_hash(argv[2]))
    elif command == "ensure-config":
        ensure_config(argv[2], require_channel(argv[3]))
    elif command == "read-config":
        print(json.dumps(read_config(argv[2])))
    elif command == "runtime":
        print(runtime_from_update(Path(argv[2]).read_text()))
    elif command == "workflow":
        ident, url = workflow_id_url(Path(argv[2]).read_text())
        print(ident)
        print(url)
    elif command == "appdrop-url":
        print(find_appdrop_url(last_json(Path(argv[2]).read_text())))
    elif command == "owner":
        print(owner_from_fullname(Path(argv[2]).read_text()))
    elif command == "state-get":
        print(load_state(argv[2]).get(argv[3], ""))
    elif command == "state-merge":
        merge_state(argv[2], json.loads(sys.stdin.read() or "{}"))
    elif command == "state-kv":
        path = argv[2]
        pairs = argv[3:]
        if len(pairs) % 2:
            raise SystemExit("state-kv needs key value pairs")
        patch = {pairs[i]: pairs[i + 1] for i in range(0, len(pairs), 2)}
        merge_state(path, patch)
    elif command == "channel":
        require_channel(argv[2])
    else:
        raise SystemExit(f"unknown helper command: {command}")


if __name__ == "__main__":
    main(sys.argv)
