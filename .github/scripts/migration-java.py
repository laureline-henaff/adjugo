"""Lit et met à jour la version Java de la construction Gradle d’Adjugo."""

import argparse
import re
import sys
from pathlib import Path

BUILD = Path("build.gradle")
README = Path("README.md")
WRAPPER = Path("gradle/wrapper/gradle-wrapper.properties")
JAVA_SOURCE = re.compile(rb"(?m)^[ \t]*sourceCompatibility[ \t]*=[ \t]*['\"](\d+)['\"][ \t]*\r?$")
JAVA_TOOLCHAIN = re.compile(rb"(?m)^([ \t]*languageVersion[ \t]*=[ \t]*JavaLanguageVersion\.of\()(\d+)(\)[ \t]*\r?)$")
JAVA_LEGACY_BLOCK = re.compile(
    rb"(?m)^java \{(\r?\n)[ \t]*sourceCompatibility[ \t]*=[ \t]*['\"](\d+)['\"]"
    rb"[ \t]*\1\}"
)
GRADLE = re.compile(
    rb"(?m)^distributionUrl=.*?/gradle-(\d+\.\d+(?:\.\d+)?)-(?:bin|all)\.zip\r?$"
)
TARGETS = ((21, "8.5"), (25, "9.1.0"))


def current_java(contents):
    versions = JAVA_SOURCE.findall(contents)
    versions.extend(m[1] for m in JAVA_TOOLCHAIN.findall(contents))
    if len(versions) != 1:
        raise ValueError("Version Java absente ou ambiguë dans build.gradle.")
    return int(versions[0])


def current_gradle():
    found = GRADLE.search(WRAPPER.read_bytes())
    if not found:
        raise ValueError("Version Gradle introuvable dans les propriétés du wrapper.")
    return found[1].decode()


def as_version(value):
    parts = tuple(map(int, value.split(".")))
    return parts + (0,) * (3 - len(parts))


def planned_java(offset):
    current = current_java(BUILD.read_bytes())
    remaining = [(java, gradle) for java, gradle in TARGETS if java > current]
    if offset >= len(remaining):
        print(f"Java {current} : aucun autre JDK LTS configuré.", file=sys.stderr)
        return

    java, minimum = remaining[offset]
    print(f"actuelle={current}")
    print(f"cible={java}")
    if as_version(current_gradle()) < as_version(minimum):
        print(f"wrapper={minimum}")


def apply(java):
    contents = BUILD.read_bytes()
    old = current_java(contents)
    if java <= old or java not in dict(TARGETS):
        raise ValueError(f"Migration Java {old} → {java} invalide.")
    target = str(java).encode()

    def legacy(match):
        sep = match[1]
        return sep.join([
            b"java {",
            b"    toolchain {",
            b"        languageVersion = JavaLanguageVersion.of(" + target + b")",
            b"    }",
            b"}",
        ])

    updated, count = JAVA_LEGACY_BLOCK.subn(legacy, contents)
    if not count:
        updated, count = JAVA_TOOLCHAIN.subn(
            lambda match: match[1] + target + match[3], contents
        )
    if count != 1 or current_java(updated) != java:
        raise ValueError("La toolchain Gradle n’a pas été mise à jour.")

    version = str(old).encode()
    readme = README.read_bytes()
    readme, stack = re.subn(
        rb"(?m)^(\| Java \| )" + version + rb"([ \t]+\|\r?)$",
        lambda m: m[1] + target + m[2], readme,
    )
    readme, requirements = re.subn(
        rb"(?m)^(- JDK )" + version + r"( ou plus récent\r?)$".encode(),
        lambda m: m[1] + target + m[2], readme,
    )
    readme, gradle = re.subn(
        rb"(?m)^(\| Build \| Gradle )\d+\.\d+(?:\.\d+)?( \(wrapper fourni\) \|\r?)$",
        lambda m: m[1] + current_gradle().encode() + m[2], readme,
    )
    if (stack, requirements, gradle) != (1, 1, 1):
        raise ValueError("Les lignes de versions attendues sont introuvables dans le README.")

    BUILD.write_bytes(updated)
    README.write_bytes(readme)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    modes.add_argument("--current", action="store_true")
    modes.add_argument("--plan", type=int, choices=(0, 1))
    modes.add_argument("--apply", type=int)
    args = parser.parse_args()
    if args.current:
        print(current_java(BUILD.read_bytes()))
    elif args.plan is not None:
        planned_java(args.plan)
    else:
        apply(args.apply)
