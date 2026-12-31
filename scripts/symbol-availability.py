#!/usr/bin/env python3
"""SF Symbols that some iOS or macOS the app runs on cannot draw.

An image whose symbol the system does not know draws nothing, and neither the
compiler nor a run on a current system says so. A string literal that is
exactly a symbol's name is held to the project's deployment targets, by the
release macOS's own list says brought the symbol. A name an image is given, and
a dotted literal that starts with a symbol's first word, is held to being a
symbol at all.

A newer symbol is drawn through `SystemSymbol`, in `PlatformChrome.swift`:
`since18("new", before: "older")` holds the new name to iOS 18's release, and
both to being symbols, since no one system draws the two.
"""

import pathlib
import plistlib
import re

from source_scan import app_swift, code_lines, report, run

SYMBOLS = pathlib.Path('/System/Library/CoreServices/CoreGlyphs.bundle/Contents/Resources/name_availability.plist')
PROJECT = pathlib.Path('Spectra.xcodeproj/project.pbxproj')

LITERAL = re.compile(r'"([a-z0-9]+(?:\.[a-z0-9]+)*)"')
GATED = re.compile(r'\bsince(\d+)\("([^"]+)", before: "([^"]+)"\)')
# What an image is given: a name, or a choice between names.
GIVEN = re.compile(r'\bsystem(?:Image|Name):([^,)]*)')
# Dotted names of other things: a string table's key, an identifier, a view's id.
OTHER = re.compile(r'(?:\bAppLocalization\.(?:string|format)\(|\baccessibilityIdentifier\(|\bid(?: = |: |\())"[^"]*"')


def version(text):
    return tuple(int(part) for part in text.split('.'))


def deployment_target(setting):
    return min(map(version, re.findall(rf'{setting}_DEPLOYMENT_TARGET = ([\d.]+);', PROJECT.read_text())))


class Symbols:
    """Apple's list: the release that brought each symbol, a year and a part,
    and the first iOS and macOS of each release."""

    def __init__(self, listed):
        self.brought = {name: version(release) for name, release in listed['symbols'].items()}
        self.words = {name.split('.')[0] for name in self.brought}
        self.systems = {version(release): {system: version(first) for system, first in systems.items()}
                        for release, systems in listed['year_to_release'].items()}

    def newest(self, **systems):
        """The newest release that every system of `systems` has."""
        return max(release for release, first in self.systems.items()
                   if all(first[system] <= oldest for system, oldest in systems.items()))

    def unknown(self, line):
        """The names on `line` that are meant as a symbol's and are none."""
        named = [name for given in GIVEN.findall(line) for name in re.findall(r'"([^"\\]*)"', given)]
        named += [name for _, *pair in GATED.findall(line) for name in pair]
        named += [name for name in LITERAL.findall(OTHER.sub('', line)) if '.' in name and name.split('.')[0] in self.words]
        return [name for name in dict.fromkeys(named) if name not in self.brought]

    def problems(self, text, floor):
        """(line number, what is wrong) for each symbol `text` draws on a
        system that lacks it, down to the release `floor`."""
        for number, line in code_lines(text):
            for name in self.unknown(line):
                yield number, f'"{name}" is not a symbol'
            for gate, name, _ in GATED.findall(line):
                if self.brought.get(name, (0,)) > self.newest(iOS=(int(gate), 0)):
                    yield number, f'"{name}" is newer than iOS {gate}'
            for name in LITERAL.findall(GATED.sub(lambda pair: f'"{pair[3]}"', line)):
                if self.brought.get(name, floor) > floor:
                    first = self.systems[self.brought[name]]
                    yield number, f'"{name}" needs ' + ' or '.join(
                        f'{system} {".".join(map(str, first[system]))}' for system in ('iOS', 'macOS'))


def scan():
    symbols = Symbols(plistlib.loads(SYMBOLS.read_bytes()))
    floor = symbols.newest(iOS=deployment_target('IPHONEOS'), macOS=deployment_target('MACOSX'))
    findings = [f'  {path}:{number}  {problem}'
                for path in app_swift() for number, problem in symbols.problems(path.read_text(), floor)]
    summary = f'{len(findings)} symbol(s) that some system the app runs on cannot draw'
    if findings:
        findings.append('  -> name a newer symbol in SystemSymbol, with the one that stands in for it')
    return report(findings, summary)


if __name__ == '__main__':
    run(scan, reads_core=False)
