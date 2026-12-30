-- Adds up to two logos (left/right) to the top of the slides.
-- Options, under logo-left and logo-right: path, path-dark, alt, height, url,
-- padding-top and padding-left (padding-right for logo-right). A bare value is the
-- path. path-dark is shown on slides with a dark background color. The slide
-- attribute header-logos=false hides the logos on a slide.

local default_height = "24px"

local function get(meta, key)
  local value = meta[key]
  if value == nil or pandoc.utils.type(value) == "boolean" then return nil end
  local s = pandoc.utils.stringify(value)
  if s == "" then return nil end
  return s
end

-- Pandoc reads metadata as text, with typographic dashes, dots and quotes. This
-- returns a value as it was typed, for paths, links and CSS.
local typed = { ["\u{2013}"] = "--", ["\u{2014}"] = "---", ["\u{2026}"] = "...", ["\u{2019}"] = "'" }

local function get_raw(meta, key)
  local value = meta[key]
  if pandoc.utils.type(value) ~= "Inlines" then return get(meta, key) end
  value = value:walk({
    Str = function(el)
      return pandoc.Str((el.text:gsub(utf8.charpattern, typed)))
    end,
    Quoted = function(el)
      local mark = el.quotetype == "SingleQuote" and "'" or '"'
      return pandoc.Inlines({ pandoc.Str(mark) }) .. el.content .. { pandoc.Str(mark) }
    end
  })
  return get({ value = value }, "value")
end

local function is_file(path)
  local file = io.open((path:gsub("[?#].*$", "")), "r")
  if file == nil then return false end
  file:close()
  return true
end

-- Makes a path from the root of the project relative to the document. Quarto does
-- this for images and links in the document, but not for added HTML.
local function from_project_root(path)
  local offset = quarto.project.offset
  if path ~= nil and offset ~= nil and path:match("^/[^/]") then return offset .. path end
  return path
end

-- Path or link. A file can have a typographic character in its name, and is then
-- used with that name.
local function get_path(meta, key)
  local as_typed = from_project_root(get_raw(meta, key))
  local as_read = from_project_root(get(meta, key))
  if as_typed ~= as_read and is_file(as_read) and not is_file(as_typed) then return as_read end
  return as_typed
end

-- CSS length; a bare number is pixels
local function length(value)
  if value ~= nil and value:match("^-?%d+%.?%d*$") then return value .. "px" end
  return value
end

local function escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function logo_html(meta, side)
  local logo = meta["logo-" .. side]
  -- false turns off a logo that is set for the whole project
  if logo == nil or pandoc.utils.type(logo) == "boolean" then return "" end
  if pandoc.utils.type(logo) ~= "table" then logo = { path = logo } end

  local src = get_path(logo, "path")
  if src == nil then return "" end

  local alt = get(logo, "alt") or "Logo"
  local height = length(get_raw(logo, "height") or default_height)
  local url = get_path(logo, "url")

  -- unset paddings fall back to the CSS defaults (see letterbox.scss)
  local top = length(get_raw(logo, "padding-top"))
  local inner = length(get_raw(logo, "padding-" .. side))
  local style = ""
  if top ~= nil then style = style .. "--logo-top: " .. top .. ";" end
  if inner ~= nil then style = style .. "--logo-side: " .. inner .. ";" end
  local style_attr = style == "" and "" or string.format(' style="%s"', escape(style))

  local function image(path, class)
    return string.format('<img%s src="%s" alt="%s" style="height: %s;">', class, escape(path), escape(alt), escape(height))
  end

  -- with a dark variant, both images are added and the scss shows one of them
  local src_dark = get_path(logo, "path-dark")
  local img
  if src_dark == nil then
    img = image(src, "")
  else
    img = image(src, ' class="quarto-revealjs-letterbox-logo-light"') ..
      image(src_dark, ' class="quarto-revealjs-letterbox-logo-dark"')
  end

  if url == nil then
    return string.format('<span class="quarto-revealjs-letterbox-logo quarto-revealjs-letterbox-logo-%s"%s>%s</span>', side, style_attr, img)
  end
  return string.format(
    '<a class="quarto-revealjs-letterbox-logo quarto-revealjs-letterbox-logo-%s"%s href="%s" target="_blank" rel="noopener">%s</a>',
    side, style_attr, escape(url), img)
end

local script = [[
<script>
(() => {
  const selector = ".quarto-revealjs-letterbox-logos";
  const slides = document.querySelector(".slides");
  slides.prepend(document.querySelector(selector));

  // Match the logos to the slide they are shown on. In print, each page has its own.
  // In the overview, they are on the first slide. They are looked up every time,
  // because Reveal replaces the elements in .slides when it leaves the scroll view.
  const updateLogos = () => {
    const shown = Reveal.isOverview() ? Reveal.getSlides()[0] : Reveal.getCurrentSlide();
    slides.querySelectorAll(selector).forEach(logos => {
      const page = logos.closest(".pdf-page");
      const slide = page ? page.querySelector("section") : shown;
      // the contrast is kept in this attribute by theme.html
      logos.classList.toggle("quarto-revealjs-letterbox-logos-on-dark",
        slide?.getAttribute("data-letterbox-contrast") === "has-dark-background");
      logos.classList.toggle("quarto-revealjs-letterbox-logos-hidden",
        slide?.getAttribute("data-header-logos") === "false");

      // slide size from the width and height reveal uses (default, set, or % of the window)
      if (!page) {
        const size = Reveal.getComputedSlideSize();
        logos.style.setProperty("--logo-aspect", size.height / size.width);
      }

      // space that logo-right takes, for the slide number next to it. It has no size
      // until the image is loaded, or if these logos are not shown.
      const right = logos.querySelector(selector.slice(0, -1) + "-right");
      if (right?.offsetWidth > 0) {
        const space = right.offsetWidth + parseFloat(getComputedStyle(right).marginRight);
        (page ?? document.documentElement).style.setProperty("--letterbox-logo-right", space + "px");
      }
    });
  };

  updateLogos();
  ["ready", "slidechanged", "resize", "overviewshown", "overviewhidden"].forEach(x => Reveal.on(x, updateLogos));
  // load events don't bubble, but they can be captured
  slides.addEventListener("load", event => {
    if (event.target.closest(selector)) updateLogos();
  }, true);
  // the scroll view is turned on and off without another event
  new MutationObserver(updateLogos).observe(document.body, { attributes: true, attributeFilter: ["class"] });

  // print: repeat the logos on every page
  Reveal.on("pdf-ready", () => {
    const logos = slides.querySelector(selector);
    document.querySelectorAll(".pdf-page").forEach(page => page.appendChild(logos.cloneNode(true)));
    updateLogos();
  });
})();
</script>]]

function Meta(meta)
  local left = logo_html(meta, "left")
  local right = logo_html(meta, "right")
  if left == "" and right == "" then return nil end

  -- include-after-body files (theme.html) are emitted before this text, so
  -- the script that moves the logos into .slides has to travel with the div
  quarto.doc.include_text("after-body",
    '<div class="quarto-revealjs-letterbox-logos">' .. left .. right .. '</div>\n' .. script)
end
