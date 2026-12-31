"""Recommend effort only. Never start jobs or change account settings."""
import sys

tiers = {
    "script": "test-run status lookup inventory table",
    "low": "docs progress git-review",
    "medium": "test-design simple-fix log-analysis",
    "high": "gameplay sprite animation art story map ai lan save integration architecture security hard-bug acceptance",
}
rank = {tag: k for k, names in enumerate(tiers.values()) for tag in names.split()}

def route(tags):
    return tuple(tiers)[max((rank.get(t.lower(), 3) for t in tags), default=3)]

if __name__ == "__main__":
    print(route(sys.argv[1:]))

