
# Diseño del Plugin CopilotFiles

## Principios de diseño

- **Separación de responsabilidades**: Parsing, aplicación y UI están en módulos independientes.
- **Centralización del estado**: La cola de parches es el único punto de verdad.
- **Interactividad**: Vista previa y confirmación antes de modificar archivos.
- **Seguridad**: Validación de rutas y metadatos antes de aplicar cualquier parche.
- **Extensibilidad**: Estructura pensada para agregar nuevos modos y fuentes de parches.

## Formato de bloque patch

```patch
file: /ruta/al/archivo.lua
mode: replace
start_line: 10
end_line: 15

-- contenido del parche --
```

## Comandos principales

- `:CopilotFilesProcessChatBuffer`
- `:CopilotFilesShowQueue`
- `:CopilotFilesApplyQueue`
- `:CopilotFilesShowPatchWindow`
