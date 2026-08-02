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

## Updating the portrait

The current high-resolution source is:

`C:\Users\Fernando\Documents\My Work\My Info\martin-fernando-hires.jpg`

The website uses the portrait in two project assets:

- `assets/fernando-martin.jpg` — square crop displayed on the homepage and
  identified as Fernando's image in `_includes/structured-data.html`
- `assets/social-preview.jpg` — 1200 × 630 derivative used for Open Graph and
  X link previews through `_quarto.yml`

When the portrait changes, replace or regenerate both assets. Then verify the
homepage image, the `Person` structured-data image and the Open Graph and X
preview-image tags before publishing.
