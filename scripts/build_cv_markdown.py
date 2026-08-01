from __future__ import annotations

import argparse
from pathlib import Path
from zipfile import ZipFile
from xml.etree import ElementTree as ET


W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
R = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}"
PKG = "{http://schemas.openxmlformats.org/package/2006/relationships}"

MAIN_HEADINGS = {
    "PROFESSIONAL EXPERIENCE",
    "EDUCATION",
    "WORKING PAPERS",
    "JOURNAL PUBLICATIONS",
    "ST. LOUIS FED REVIEW ARTICLES",
    "BOOK CHAPTERS",
    "FEDERAL RESERVE BANK OF ST. LOUIS PUBLICATIONS",
    "BLOG POSTS",
    "OTHER PUBLICATIONS",
    "PROFESSIONAL ACTIVITIES",
    "GRANTS AND AWARDS",
    "PRESENTATIONS",
    "DISCUSSANT",
    "PUBLIC OUTREACH",
    "TEACHING EXPERIENCE",
    "GRAUDATE STUDENTS SUPERVISED",
}

SUBHEADINGS = {
    "Refereeing activities",
    "Conference organization",
    "Other",
    "Media Interviews",
    "Presentations and public events",
    "GRADUATE",
    "UNDERGRADUATE",
    "UNDERGRADUATE (Recitation Instructor/TA/Grader)",
}

DISPLAY_NAMES = {
    "ST. LOUIS FED REVIEW ARTICLES": "St. Louis Fed Review Articles",
    "FEDERAL RESERVE BANK OF ST. LOUIS PUBLICATIONS": "Federal Reserve Bank of St. Louis Publications",
    "GRAUDATE STUDENTS SUPERVISED": "Graduate Students Supervised",
}


def escape_markdown(text: str) -> str:
    return text.replace("[", "\\[").replace("]", "\\]")


def paragraph_markdown(paragraph: ET.Element, relationships: dict[str, str]) -> str:
    parts: list[str] = []
    for child in paragraph:
        if child.tag == W + "hyperlink":
            label = "".join(node.text or "" for node in child.iter(W + "t"))
            relationship_id = child.attrib.get(R + "id")
            target = relationships.get(relationship_id or "", "")
            if target:
                parts.append(f"[{escape_markdown(label)}]({target})")
            else:
                parts.append(label)
        elif child.tag == W + "r":
            parts.append("".join(node.text or "" for node in child.iter(W + "t")))
    return "".join(parts).strip()


def plain_text(paragraph: ET.Element) -> str:
    return "".join(node.text or "" for node in paragraph.iter(W + "t")).strip()


def convert(source: Path, destination: Path) -> None:
    with ZipFile(source) as archive:
        document = ET.fromstring(archive.read("word/document.xml"))
        relationship_root = ET.fromstring(archive.read("word/_rels/document.xml.rels"))
        relationships = {
            relationship.attrib["Id"]: relationship.attrib.get("Target", "")
            for relationship in relationship_root.findall(PKG + "Relationship")
        }

    paragraphs = document.find(W + "body").findall(W + "p")
    cv_date = plain_text(paragraphs[1])
    lines = [
        "---",
        'title: "Curriculum Vitae"',
        'description: "Curriculum vitae for Fernando M. Martin"',
        "toc: true",
        'toc-title: "On this page"',
        "---",
        "",
        "::: {.cv-lead}",
        "Fernando M. Martin  ",
        "Senior Economic Policy Advisor II  ",
        "Federal Reserve Bank of St. Louis  ",
        f"Updated {cv_date}",
        "",
        "[Email](mailto:Fernando.M.Martin@stls.frb.org) · [Federal Reserve profile](https://www.stlouisfed.org/research/economists/martin) · [Download CV (PDF)](assets/martin-cv.pdf){.cv-download}",
        ":::",
        "",
    ]

    started = False
    for paragraph in paragraphs:
        text = plain_text(paragraph)
        if not text:
            continue
        if text == "PROFESSIONAL EXPERIENCE":
            started = True
        if not started:
            continue

        markdown = paragraph_markdown(paragraph, relationships)
        if text in MAIN_HEADINGS:
            label = DISPLAY_NAMES.get(text, text.title())
            lines.extend([f"## {label}", ""])
        elif text in SUBHEADINGS:
            lines.extend([f"### {text.title() if text.isupper() else text}", ""])
        else:
            lines.extend([markdown, ""])

    destination.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description="Convert Fernando Martin's Word CV to Quarto Markdown.")
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    convert(args.source, args.destination)


if __name__ == "__main__":
    main()
