# quarto-brand-kelp <img src="_extensions/kelp/assets/favicon.svg" alt="Kelp" height="40" align="right">

[![deploy](https://github.com/royfrancis/quarto-brand-kelp/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-brand-kelp/actions/workflows/main.yml)

A Quarto extension to add shared colors, fonts and light and dark mode to Quarto projects

![](preview.webp)

## Features

- Teal and slate colors with amber highlights
- Matching fonts for text, headings and code
- Favicon for websites
- Light and dark mode
- Styles for HTML documents, websites and RevealJS presentations
- Letterbox format for RevealJS presentations
- HTML format with shared defaults for reports and websites
- Observable JS widgets in the style of the brand
- Shortcodes for the current year, date and time

## Install

- Requires Quarto >= 1.8.25
- In the root of the Quarto project (a `_quarto.yml` file is required), run in the terminal:

```bash
quarto add royfrancis/quarto-brand-kelp
```

## Usage

Quarto applies the brand automatically. Remove any local `_brand.yml` from the project.

To turn the brand off for a single page, add this to the page:

```yaml
brand: false
```

Pages can use a format with shared defaults:

```yaml
format: kelp-html
```

It turns on the table of contents, section numbers, smooth scrolling, code copy buttons, wrapped code lines and lightbox for images. It also sets left-aligned figures, tables in the kable style and dates such as 05-Jan-2026. A document or project can change any of them. Pages with `format: html` are not affected.

Letterbox slides have a border on a gray page, with logos at the top. To use them, set the format of the presentation:

```yaml
format: kelp-revealjs
```

This format sets the slide size, font size, transition, slide number and chalkboard. A document can change any of them. The logos and the cover image are optional:

```yaml
hero: cover.webp
format:
  kelp-revealjs:
    logo-left:
      path: logo-left.svg
      alt: Left logo
    logo-right:
      path: logo-right.svg
      path-dark: logo-right-dark.svg
      alt: Right logo
```

The `hero` image is shown beside the title on the cover. The `path-dark` image replaces a logo on dark slides. All logo options are described in [quarto-revealjs-letterbox](https://github.com/royfrancis/quarto-revealjs-letterbox/tree/develop#options). To render a single file with `embed-resources: true`, also set `chalkboard: false`.

The favicon of the brand is added to websites. Quarto also shows it in the navbar, as the small logo of the brand, in teal for light mode and olive for dark mode. On a website with only a sidebar, it takes the place of the title there. To leave it out, add `logo: false` under the existing `navbar` or `sidebar` in `_quarto.yml`. Typst PDFs show the icon on the page unless the document sets `brand: false`. The favicon is an SVG file. To use the PNG version, set `favicon: _extensions/royfrancis/kelp/assets/favicon.png` under `website`, or set the path of another favicon there.

To update the extension to the latest version, run:

```bash
quarto update royfrancis/quarto-brand-kelp
```

For examples, see the [documentation](https://royfrancis.github.io/quarto-brand-kelp/).

## Shortcodes

| Shortcode | Output |
|---|---|
| `{{< current_year >}}` | Year, such as 2026 |
| `{{< current_date >}}` | Date as DD-MMM-YYYY |
| `{{< current_time >}}` | Time as HH:MM:SS |

## Size limit on Linux

Quarto passes the brand and the settings of a page to Pandoc in one environment variable, which [Linux limits](https://man7.org/linux/man-pages/man2/execve.2.html) to 128 KB. The brand uses most of it. A page that goes over the limit renders on macOS but fails on Linux, including GitHub Actions, with this error:

```
Failed to spawn 'pandoc': Argument list too long (os error 7)
```

To avoid it, keep long CSS or scripts in a file instead of writing them in the page settings:

```yaml
format:
  html:
    include-in-header:
      file: header.html
```

## Acknowledgements

- [brand.yml](https://posit-dev.github.io/brand-yml/)
- [quarto-revealjs-letterbox](https://github.com/royfrancis/quarto-revealjs-letterbox) 3.1.0, included under its MIT license, and the [original](https://github.com/EmilHvitfeldt/quarto-revealjs-letterbox) it is based on
- [Quarto](https://quarto.org/)

---

2027 • Roy Francis
