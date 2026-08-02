# Fernando M. Martin — personal website

This is a Quarto website hosted for free on GitHub Pages.

## Updating the site

The site currently follows a managed workflow: edit the source files, render
and inspect the site locally, then commit and push `main`. GitHub Actions
automatically renders and deploys the public website after each push.

The main editable files are:

- `index.qmd` — homepage selections and latest policy writing
- `research.qmd` — research publications
- `policy.qmd` — policy publications and blog posts
- `about.qmd` — biography and profile links
- `cv.qmd` — generated HTML curriculum vitae (do not edit by hand)
- `assets/martin-cv.pdf` — downloadable PDF curriculum vitae

To preview interactively while editing:

```powershell
quarto preview
```

To rebuild the HTML CV after updating the Word CV:

```powershell
python scripts/build_cv_markdown.py "C:\Users\Fernando\Documents\My Work\My Info\martin_CV.docx" cv.qmd
```

Replace `assets/martin-cv.pdf` with the latest PDF before rendering and
publishing a CV update.
