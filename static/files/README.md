# Resume PDFs

Drop the two resume files here. The `{{< resume >}}` shortcode on /about/
looks for these exact names (configured in `hugo.toml` under `[params.resume]`):

    resume-en.pdf    English
    resume-de.pdf    Deutsch

A missing file is not an error — the page prints the path it is waiting for
instead of an empty viewer.
