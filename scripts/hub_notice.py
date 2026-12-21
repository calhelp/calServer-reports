#!/usr/bin/env python3
"""Hinweisseite: die Vorlagen gibt es jetzt im calServer Hub.

Ersetzt auf GitHub Pages die Start- und die Downloads-Seite, sobald die
Repository-Variable PAGES_DOWNLOADS=off gesetzt ist (publish-downloads.yml).
Alte Lesezeichen und Links aus der calServer-Doku landen so beim Hub statt bei
einem 404.

  python3 scripts/hub_notice.py <hub-url> <ziel.html> [<ziel.html> ...]
"""

from __future__ import annotations

import html
import sys
from pathlib import Path
from urllib.parse import urlparse

PAGE = """<!doctype html>
<html lang="de">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="robots" content="noindex" />
    <title>calServer Vorlagen sind umgezogen</title>
    <link rel="canonical" href="{url}" />
    <style>
      body {{ font-family: system-ui, sans-serif; background: #f5f7fb; color: #1f2937; margin: 0; }}
      main {{ max-width: 40rem; margin: 12vh auto; background: #fff; padding: 2.5rem; border-radius: 12px;
             box-shadow: 0 1px 3px rgba(0,0,0,.08); }}
      h1 {{ font-size: 1.6rem; margin-top: 0; }}
      a.button {{ display: inline-block; background: #1d4ed8; color: #fff; padding: .7rem 1.2rem;
                  border-radius: 8px; text-decoration: none; font-weight: 600; }}
      p {{ line-height: 1.55; }}
    </style>
  </head>
  <body>
    <main>
      <h1>Die calServer-Vorlagen sind in den calServer Hub umgezogen</h1>
      <p>
        Berichte, Etiketten, Status- und Ticket-Einrichtungen, Kategorien,
        Prüfpläne und Wiki-Vorlagen für calServer gibt es jetzt im calServer
        Hub. Ansehen kann sie jeder, herunterladen kostenlos nach der Anmeldung
        im Portal.
      </p>
      <p><a class="button" href="{url}">Zu den Vorlagen im Hub</a></p>
    </main>
  </body>
</html>
"""


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    url = argv[1]
    if urlparse(url).scheme != "https":
        print(f"Hub-Adresse muss mit https:// beginnen: {url}", file=sys.stderr)
        return 2
    page = PAGE.format(url=html.escape(url, quote=True))
    for target in argv[2:]:
        Path(target).parent.mkdir(parents=True, exist_ok=True)
        Path(target).write_text(page, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
