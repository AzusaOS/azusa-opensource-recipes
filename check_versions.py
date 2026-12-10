#!/usr/bin/env python3
"""
Check for outdated packages by comparing local recipe versions against
upstream versions tracked by Repology (repology.org).

Usage:
    ./check_versions.py                    # Check all packages
    ./check_versions.py dev-libs/openssl   # Check specific package(s)
    ./check_versions.py dev-libs/          # Check all packages in a category
    ./check_versions.py --refresh          # Ignore cache, re-fetch everything
    ./check_versions.py --cache-days 7     # Cache validity in days (default: 1)
    ./check_versions.py --json             # Output as JSON
"""

import argparse
import json
import os
import re
import sys
import time
from pathlib import Path
from datetime import datetime, timedelta

try:
    import requests
except ImportError:
    sys.exit("Error: 'requests' module required. Install with: pip install requests")

try:
    from packaging.version import Version, InvalidVersion
except ImportError:
    sys.exit("Error: 'packaging' module required. Install with: pip install packaging")

REPO_DIR = Path(__file__).resolve().parent
CACHE_FILE = REPO_DIR / ".version_cache.json"
REPOLOGY_API = "https://repology.org/api/v1/project"
USER_AGENT = "apkg-recipe-checker/1.0 (https://github.com/user/apkg-recipes)"
RATE_LIMIT_DELAY = 1.1  # seconds between API requests

# Categories that typically use prefixed names in Repology
CATEGORY_PREFIX_MAP = {
    "dev-python": "python:",
    "dev-perl": "perl:",
    "dev-ruby": "ruby:",
    "dev-haskell": "haskell:",
    "dev-php": "php:",
    "dev-nodejs": "node:",
    "dev-lisp": "lisp:",
}

# Manual overrides for packages where the name doesn't match Repology
# Add entries here as needed: "category/dirname": "repology-project-name"
NAME_OVERRIDES = {
    # "dev-libs/example": "example-lib",
}

# Directories that aren't packages
SKIP_DIRS = {"common", "azusa", "cross-arm64", "cross-mingw32", ".git"}


def parse_version_from_filename(filename, pkg_name):
    """Extract version from a recipe filename like 'openssl-3.5.2.sh'."""
    # Strip .sh extension
    stem = filename.removesuffix(".sh")
    # Remove package name prefix and the dash separator
    prefix = pkg_name + "-"
    if stem.startswith(prefix):
        return stem[len(prefix):]
    return None


def normalize_version(v):
    """Normalize version string for comparison. Returns (Version, original_str) or None."""
    if not v:
        return None
    # Clean up common version suffixes
    clean = v
    # Handle Gentoo-style suffixes like _p26, _rc1, _beta2
    clean = re.sub(r'_p(\d+)$', '.post\\1', clean)
    clean = re.sub(r'_rc(\d+)$', 'rc\\1', clean)
    clean = re.sub(r'_beta(\d+)$', 'b\\1', clean)
    clean = re.sub(r'_alpha(\d+)$', 'a\\1', clean)
    try:
        return Version(clean)
    except InvalidVersion:
        return None


def get_local_packages(filters=None):
    """Scan the repo and return dict of {category/name: highest_version_str}."""
    packages = {}

    for category_dir in sorted(REPO_DIR.iterdir()):
        if not category_dir.is_dir():
            continue
        if category_dir.name in SKIP_DIRS or category_dir.name.startswith("."):
            continue

        for pkg_dir in sorted(category_dir.iterdir()):
            if not pkg_dir.is_dir():
                continue

            full_name = f"{category_dir.name}/{pkg_dir.name}"

            # Apply filters if specified
            if filters:
                matched = False
                for f in filters:
                    if f.endswith("/"):
                        if full_name.startswith(f):
                            matched = True
                            break
                    elif full_name == f:
                        matched = True
                        break
                if not matched:
                    continue

            # Find all .sh recipe files and extract versions
            versions = []
            for sh_file in pkg_dir.glob("*.sh"):
                ver = parse_version_from_filename(sh_file.name, pkg_dir.name)
                if ver:
                    nv = normalize_version(ver)
                    if nv:
                        versions.append((nv, ver))

            if versions:
                # Pick the highest version
                versions.sort(key=lambda x: x[0], reverse=True)
                packages[full_name] = versions[0][1]  # original string

    return packages


def repology_project_name(category_name):
    """Map a local category/name to a Repology project name."""
    if category_name in NAME_OVERRIDES:
        return NAME_OVERRIDES[category_name]

    category, name = category_name.split("/", 1)

    # Check if this category uses a prefix in Repology
    prefix = CATEGORY_PREFIX_MAP.get(category, "")
    return prefix + name


def query_repology(project_name, session):
    """Query Repology API for a project. Returns the newest version string or None."""
    url = f"{REPOLOGY_API}/{project_name}"
    try:
        r = session.get(url, timeout=15)
        if r.status_code == 404:
            return None
        r.raise_for_status()
        data = r.json()
    except (requests.RequestException, json.JSONDecodeError) as e:
        print(f"  WARNING: API error for {project_name}: {e}", file=sys.stderr)
        return None

    # Find the newest version(s)
    newest_versions = set()
    for pkg in data:
        if pkg.get("status") == "newest":
            newest_versions.add(pkg["version"])

    if not newest_versions:
        return None

    # Return the highest "newest" version
    parsed = []
    for v in newest_versions:
        nv = normalize_version(v)
        if nv:
            parsed.append((nv, v))
    if parsed:
        parsed.sort(key=lambda x: x[0], reverse=True)
        return parsed[0][1]
    # Fall back to string sort
    return sorted(newest_versions)[-1]


def load_cache():
    """Load cached Repology results."""
    if CACHE_FILE.exists():
        try:
            with open(CACHE_FILE) as f:
                return json.load(f)
        except (json.JSONDecodeError, OSError):
            pass
    return {}


def save_cache(cache):
    """Save cache to disk."""
    try:
        with open(CACHE_FILE, "w") as f:
            json.dump(cache, f, indent=2, sort_keys=True)
    except OSError as e:
        print(f"WARNING: Could not save cache: {e}", file=sys.stderr)


def is_cache_fresh(entry, max_age_days):
    """Check if a cache entry is still valid."""
    ts = entry.get("timestamp")
    if not ts:
        return False
    cached_time = datetime.fromisoformat(ts)
    return datetime.now() - cached_time < timedelta(days=max_age_days)


def compare_versions(local_str, upstream_str):
    """Compare two version strings. Returns:
       -1 if local < upstream (outdated)
        0 if local == upstream (up to date)
        1 if local > upstream (ahead)
       None if comparison failed
    """
    lv = normalize_version(local_str)
    uv = normalize_version(upstream_str)
    if lv is None or uv is None:
        return None
    if lv < uv:
        return -1
    elif lv == uv:
        return 0
    else:
        return 1


def main():
    parser = argparse.ArgumentParser(
        description="Check for outdated packages against Repology"
    )
    parser.add_argument(
        "filters", nargs="*",
        help="Package names (category/name) or categories (category/) to check"
    )
    parser.add_argument(
        "--refresh", action="store_true",
        help="Ignore cache and re-fetch all packages"
    )
    parser.add_argument(
        "--cache-days", type=float, default=1,
        help="Cache validity in days (default: 1)"
    )
    parser.add_argument(
        "--json", action="store_true", dest="json_output",
        help="Output results as JSON"
    )
    parser.add_argument(
        "--all", action="store_true",
        help="Show all packages, not just outdated ones"
    )
    args = parser.parse_args()

    # Discover local packages
    packages = get_local_packages(args.filters if args.filters else None)
    if not packages:
        print("No packages found.", file=sys.stderr)
        return 1

    print(f"Found {len(packages)} local packages. Checking upstream versions...",
          file=sys.stderr)

    # Load cache
    cache = {} if args.refresh else load_cache()

    session = requests.Session()
    session.headers["User-Agent"] = USER_AGENT

    results = []
    fetched = 0
    cached_hits = 0

    for i, (pkg_name, local_ver) in enumerate(sorted(packages.items()), 1):
        repology_name = repology_project_name(pkg_name)

        # Check cache
        cache_key = repology_name
        if cache_key in cache and is_cache_fresh(cache[cache_key], args.cache_days):
            upstream_ver = cache[cache_key].get("newest")
            cached_hits += 1
        else:
            # Rate limit
            if fetched > 0:
                time.sleep(RATE_LIMIT_DELAY)

            upstream_ver = query_repology(repology_name, session)

            # If no results with prefix, try without for dev-python etc.
            category = pkg_name.split("/")[0]
            if upstream_ver is None and category in CATEGORY_PREFIX_MAP:
                time.sleep(RATE_LIMIT_DELAY)
                bare_name = pkg_name.split("/")[1]
                upstream_ver = query_repology(bare_name, session)
                if upstream_ver:
                    repology_name = bare_name
                    cache_key = bare_name
                fetched += 1

            cache[cache_key] = {
                "newest": upstream_ver,
                "timestamp": datetime.now().isoformat(),
            }
            fetched += 1

            # Periodic cache save
            if fetched % 50 == 0:
                save_cache(cache)

        cmp = compare_versions(local_ver, upstream_ver) if upstream_ver else None

        status = "unknown"
        if cmp == -1:
            status = "outdated"
        elif cmp == 0:
            status = "current"
        elif cmp == 1:
            status = "ahead"
        elif upstream_ver is None:
            status = "not-found"

        results.append({
            "package": pkg_name,
            "local": local_ver,
            "upstream": upstream_ver,
            "repology_name": repology_name,
            "status": status,
        })

        # Progress indicator
        if not args.json_output:
            symbol = {"outdated": "!", "current": "=", "ahead": "+",
                      "not-found": "?", "unknown": "?"}[status]
            if args.all or status == "outdated":
                print(f"  [{symbol}] {pkg_name}: {local_ver} -> {upstream_ver or '?'}",
                      file=sys.stderr)
            if i % 100 == 0:
                print(f"  ... checked {i}/{len(packages)} "
                      f"({cached_hits} cached, {fetched} fetched)", file=sys.stderr)

    # Save final cache
    save_cache(cache)

    # Output results
    outdated = [r for r in results if r["status"] == "outdated"]
    current = [r for r in results if r["status"] == "current"]
    ahead = [r for r in results if r["status"] == "ahead"]
    not_found = [r for r in results if r["status"] == "not-found"]

    if args.json_output:
        display = results if args.all else outdated
        print(json.dumps(display, indent=2))
    else:
        print(f"\n{'='*70}", file=sys.stderr)
        print(f"Results: {len(current)} current, {len(outdated)} outdated, "
              f"{len(ahead)} ahead, {len(not_found)} not found in Repology",
              file=sys.stderr)
        print(f"({'cached' if cached_hits else 'fetched'}: "
              f"{cached_hits} cached, {fetched} API calls)", file=sys.stderr)
        print(f"{'='*70}", file=sys.stderr)

        if outdated:
            print(f"\nOutdated packages ({len(outdated)}):\n")
            # Find max widths for alignment
            max_pkg = max(len(r["package"]) for r in outdated)
            max_local = max(len(r["local"]) for r in outdated)
            for r in sorted(outdated, key=lambda x: x["package"]):
                print(f"  {r['package']:<{max_pkg}}  "
                      f"{r['local']:>{max_local}}  ->  {r['upstream']}")
        else:
            print("\nAll packages are up to date!")

        if args.all and not_found:
            print(f"\nNot found in Repology ({len(not_found)}):")
            for r in sorted(not_found, key=lambda x: x["package"]):
                print(f"  {r['package']} ({r['local']})")

    return 1 if outdated else 0


if __name__ == "__main__":
    sys.exit(main())
