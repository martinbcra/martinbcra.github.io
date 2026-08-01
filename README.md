# Fernando M. Martin — personal website

This is a Quarto website designed for free hosting on GitHub Pages.

## Update the site

The main editable files are:

- `index.qmd` — homepage selections and latest policy writing
- `research.qmd` — research publications
- `policy.qmd` — policy publications and blog posts
- `about.qmd` — biography and profile links
- `cv.qmd` — HTML curriculum vitae
- `assets/martin-cv.pdf` — downloadable PDF curriculum vitae

You can edit any `.qmd` file in a text editor or directly on GitHub. Each push to `main` triggers the included GitHub Pages workflow.

To preview locally, open a terminal in this folder and run:

```powershell
quarto preview
```

To rebuild the HTML CV after updating the Word CV locally, run:

```powershell
python scripts/build_cv_markdown.py "C:\Users\Fernando\Documents\My Work\My Info\martin_CV.docx" cv.qmd
```

Then replace `assets/martin-cv.pdf` with the latest PDF before committing.

