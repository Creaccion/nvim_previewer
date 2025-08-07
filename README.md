# nvim_previewer

Previsualizador de archivos DOT, SVG, Markdown y HTML en Neovim usando WezTerm.


## Características

- Preview automático o manual de archivos `.dot`, `.svg`, `.md`, `.markdown`, `.html`, `.htm`.
- Usa WezTerm para mostrar imágenes generadas a partir de los archivos fuente.
- Cierra automáticamente la ventana de preview al cerrar el buffer o salir de Neovim.
- Modular y extensible.

## Instalación

### 1. Instala las dependencias externas

Debes tener en tu sistema:

- [WezTerm](https://wezfurlong.org/wezterm/)
- [Graphviz](https://graphviz.gitlab.io/) (`dot`)
- [librsvg](https://wiki.gnome.org/Projects/LibRsvg) (`rsvg-convert`)
- [Pandoc](https://pandoc.org/) (`pandoc`)
- [wkhtmltoimage](https://wkhtmltopdf.org/downloads.html) (`wkhtmltoimage`)
- [fswatch](https://github.com/emcrisostomo/fswatch) (macOS) o `inotifywait` (Linux)

Ejemplo en Ubuntu:
```sh
sudo apt install wezterm graphviz librsvg2-bin pandoc wkhtmltopdf inotify-tools
```

Ejemplo en macOS (Homebrew):
```sh
brew install wezterm graphviz librsvg pandoc wkhtmltopdf fswatch
```

### 2. Instala el plugin

Con [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "Creaccion/nvim_previewer",
  config = function()
    require('nvim_previewer').setup({
      width = 80,
      height = 40,
    })
  end
}
```

O con [packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use {
  "Creaccion/nvim_previewer",
  config = function()
    require('nvim_previewer').setup({
      width = 80,
      height = 40,
    })
  end
}
```

### 3. Configura autocmds y comandos

```lua
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = {"*.dot", "*.svg", "*.md", "*.markdown", "*.html", "*.htm"},
  callback = function(args)
    require('nvim_previewer').preview(args.file)
  end,
})

vim.api.nvim_create_user_command("PreviewFile", function(opts)
  require('nvim_previewer').preview(opts.args ~= "" and opts.args or vim.fn.expand("%:p"))
end, { nargs = "?" })
```

## Uso

- Abre un archivo soportado y el preview aparecerá automáticamente en una ventana de WezTerm.
- O ejecuta `:PreviewFile` para previsualizar el archivo actual.

## Notas

- El preview se actualiza automáticamente al guardar el archivo.
- El pane de WezTerm se cierra al cerrar el buffer o salir de Neovim.
- Puedes ajustar el tamaño del preview con la opción `width` y `height` en `setup`.

## Ejemplo de SVG de prueba

```svg
<svg width="200" height="200" xmlns="http://www.w3.org/2000/svg">
  <circle cx="100" cy="100" r="80" fill="red" stroke="black" stroke-width="4"/>
  <text x="100" y="110" font-size="30" text-anchor="middle" fill="white" font-family="Arial">SVG</text>
</svg>
