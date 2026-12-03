"""Import zsh history into fish history (fish_history YAML format).

Reads a zsh extended-history file, joins multiline commands, drops
commands with zsh-only syntax fish cannot run, and appends the rest to
fish_history preserving their original timestamps. Skips commands that
already exist in fish_history so it can be re-run safely.

Usage:
    python3 zsh_to_fish.py            # import
    python3 zsh_to_fish.py --dry-run  # report without writing
"""

import argparse
import os
import re
import sys

ZSH_HISTORY = os.path.expanduser('~/.zsh_history')
FISH_HISTORY = os.path.expanduser(
    os.environ.get('XDG_DATA_HOME', os.path.expanduser('~/.local/share'))
    + '/fish/fish_history')

# ": 1234567890:0;command" — duration may be empty.
ZSH_META = re.compile(r'^: (\d+):\d*;(.*)$')

# Zsh syntax fish cannot run (checked after line joining).
ZSH_ONLY_SYNTAX = (
    r'^\S+=',   # VAR=value prefix assignment
    r'\$\{',    # ${...} parameter expansion
    r'\$\(\(',  # $((...)) arithmetic
    r'\$\(',    # $(...) command substitution
    r'<\(',     # <(...) process substitution
    r'>\(',     # >(...) process substitution
    r'=\(',     # =(...) process substitution
    r'`',       # backtick substitution
    r'\[ ',     # [ ... test bracket (ambiguous in fish)
    r'!!',      # history expansion
    r'!\$',
    r'!\^',
    r'!\s*\d',
)

ZSH_ONLY = re.compile('|'.join(ZSH_ONLY_SYNTAX))


def strip_eol_backslash(body):
    """Drop the backslash that escapes the file's newline."""
    return body[:-1] if body.endswith('\\') else body


def join_continuations(lines):
    """Group physical lines into logical commands.

    Zsh stores an embedded newline as a backslash-newline: every line
    of a multiline command except the last ends with a backslash, and
    only the first physical line carries the meta prefix. Lines without
    the prefix continue the previous command.
    """
    commands = []
    for line in lines:
        meta = ZSH_META.match(line)
        if meta:
            commands.append([meta.group(1), strip_eol_backslash(meta.group(2))])
        elif commands:
            commands[-1][1] += '\n' + strip_eol_backslash(line)
    return commands


def yaml_escape(text):
    """Escape for a fish_history double-quoted scalar."""
    return (text.replace('\\', '\\\\')
                .replace('"', '\\"')
                .replace('\n', '\\n')
                .replace('\t', '\\t')
                .replace('\r', '\\r'))


def yaml_unescape(text):
    """Reverse yaml_escape for a double-quoted scalar."""
    if len(text) >= 2 and text.startswith('"') and text.endswith('"'):
        text = (text[1:-1].replace('\\\\', '\x00').replace('\\"', '"')
                .replace('\\n', '\n').replace('\\t', '\t')
                .replace('\\r', '\r').replace('\x00', '\\'))
    return text


def existing_commands(path):
    """Return the set of unescaped command bodies already in a fish history file."""
    seen = set()
    try:
        with open(path, encoding='utf-8', errors='replace') as f:
            for line in f:
                if line.startswith('- cmd: '):
                    seen.add(yaml_unescape(line[len('- cmd: '):].rstrip('\n')))
    except FileNotFoundError:
        pass
    return seen


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--dry-run', action='store_true',
                        help='report what would be added without writing')
    opts = parser.parse_args()

    try:
        with open(ZSH_HISTORY, encoding='utf-8', errors='replace') as f:
            lines = [line.rstrip('\n') for line in f]
    except FileNotFoundError:
        sys.exit('no zsh history at %s' % ZSH_HISTORY)

    known = existing_commands(FISH_HISTORY)
    added = skipped_dup = skipped_syntax = 0
    entries = []

    for timestamp, command in join_continuations(lines):
        command = command.strip()
        if not command:
            continue
        if ZSH_ONLY.search(command):
            skipped_syntax += 1
            continue
        if command in known:
            skipped_dup += 1
            continue
        known.add(command)
        entries.append('- cmd: "%s"\n  when: %s\n'
                       % (yaml_escape(command), timestamp))
        added += 1

    if opts.dry_run or not entries:
        print('added %d, skipped %d duplicates, skipped %d zsh-only'
              % (added, skipped_dup, skipped_syntax))
        if opts.dry_run:
            for entry in entries:
                sys.stdout.write(entry)
        return

    # fish may have rewritten the file concurrently: re-append only if
    # the last line is complete, never start a mid-entry.
    needs_newline = False
    try:
        with open(FISH_HISTORY, 'rb') as f:
            f.seek(0, os.SEEK_END)
            if f.tell():
                f.seek(-1, os.SEEK_END)
                needs_newline = f.read(1) != b'\n'
    except FileNotFoundError:
        pass

    with open(FISH_HISTORY, 'a', encoding='utf-8') as out:
        if needs_newline:
            out.write('\n')
        out.writelines(entries)
    print('added %d entries to %s, skipped %d duplicates, skipped %d zsh-only'
          % (added, FISH_HISTORY, skipped_dup, skipped_syntax))


if __name__ == '__main__':
    main()
