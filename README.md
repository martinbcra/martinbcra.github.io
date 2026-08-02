# Fernando M. Martin — personal website

This is a Quarto website designed for free hosting on GitHub Pages.

## Update the site

The easiest local workflow is to double-click `Update Website.cmd`. It rebuilds
the HTML CV from the Word CV, copies the latest PDF, renders the complete site
and opens the local homepage for review. It does not publish anything.

The same update can be run from PowerShell in this folder:

```powershell
.\update-site.ps1
```

To update, review and then publish, run:

```powershell
.\update-site.ps1 -Publish
```

Alternatively, double-click `Publish Website.cmd`.

Publication is never automatic: the script displays the pending Git changes
and requires `YES` before it commits and pushes them. GitHub Pages then rebuilds
the public site.

The main editable files are:

- `index.qmd` — homepage selections and latest policy writing
- `research.qmd` — research publications
- `policy.qmd` — policy publications and blog posts
- `about.qmd` — biography and profile links
- `cv.qmd` — generated HTML curriculum vitae (do not edit by hand)
- `assets/martin-cv.pdf` — downloadable PDF curriculum vitae

You can edit any `.qmd` file in a text editor or directly on GitHub. Each push to `main` triggers the included GitHub Pages workflow.

To preview interactively while editing, open a terminal in this folder and run:

```powershell
quarto preview
```

To rebuild the HTML CV after updating the Word CV locally, run:

```powershell
python scripts/build_cv_markdown.py "C:\Users\Fernando\Documents\My Work\My Info\martin_CV.docx" cv.qmd
```

Then replace `assets/martin-cv.pdf` with the latest PDF before committing. The
`update-site.ps1` script performs both of these CV steps automatically.
