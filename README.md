# quarto-brand-kelp [![deploy](https://github.com/royfrancis/quarto-brand-kelp/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-brand-kelp/actions/workflows/main.yml)

A Quarto extension to add shared colors, fonts and light and dark mode to Quarto projects

![](preview.webp)

## Features

- Teal and slate colors with amber highlights
- Matching fonts for text, headings and code
- Light and dark mode
- Styles for HTML documents, websites and RevealJS presentations
- Shortcodes for the current year, date and time

## Install

- Requires Quarto >= 1.8.0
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

To update the extension to the latest version, run:

```bash
quarto update royfrancis/quarto-brand-kelp
```

For examples, see the [documentation](https://royfrancis.github.io/quarto-brand-kelp/).

## Shortcodes

| Shortcode | Output |
|---|---|
| `{{< current_year >}}` | Year, such as 2026 |
| `{{< current_date >}}` | Date as DD-MM-YYYY |
| `{{< current_time >}}` | Time as HH:MM:SS |

## Acknowledgements

- [brand.yml](https://posit-dev.github.io/brand-yml/)
- [Quarto](https://quarto.org/)

---

2027 • Roy Francis
