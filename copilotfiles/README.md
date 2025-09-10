# CopilotFiles Patch Plugin

Este plugin para Neovim permite identificar, visualizar y aplicar bloques `patch` generados por CopilotChat directamente en tus archivos de proyecto.

## Características principales

- Extracción automática de bloques patch desde respuestas de CopilotChat.
- Cola de parches pendientes, con visualización y gestión.
- Aplicación manual o en lote de parches a archivos existentes.
- Vista previa y confirmación antes de aplicar cambios.
- Integración con comandos y autocmds de Neovim.

## Instalación

1. Copia la carpeta `lua/copilotfiles` en tu configuración de Neovim.
2. Requiere Neovim 0.8+ y soporte para Lua.

## Uso

- Procesa el buffer de CopilotChat:
  ```
  :CopilotFilesProcessChatBuffer
  ```
- Muestra la cola de parches:
  ```
  :CopilotFilesShowQueue
  ```
- Aplica todos los parches:
  ```
  :CopilotFilesApplyQueue
  ```
- Limpia la cola:
  ```
  :CopilotFilesClearQueue
  ```
- Visualiza y aplica parches individualmente:
  ```
  :CopilotFilesShowPatchWindow
  ```

## Contribuciones

¡Bienvenidas! Revisa `ARCHITECTURE.md` y `DESIGN.md` para detalles técnicos.
```

```markdown path=/Users/ralbertomerinocolipe/workspaces/personal/nvim/copilotfiles/ARCHITECTURE.md start_line=1 end_line=26
# Arquitectura del Plugin CopilotFiles

## Componentes principales

- **init.lua**: Orquestador principal, gestiona la cola de parches y comandos de usuario.
- **patch_parser.lua**: Módulo dedicado a la extracción y parsing de bloques patch.
- **file_manager.lua**: Encargado de la aplicación segura de parches a archivos.
- **patch_window.lua**: Interfaz visual para gestionar y aplicar parches individualmente.

## Flujo de trabajo

1. El usuario procesa el buffer de CopilotChat.
2. `patch_parser.lua` extrae y valida los bloques patch.
3. Los parches se agregan a la cola central (`init.lua`).
4. El usuario puede visualizar la cola, aplicar parches en lote o individualmente.
5. `file_manager.lua` aplica los cambios, mostrando preview y confirmación.

## Sincronización

- La cola de parches se mantiene centralizada y sincronizada con la ventana visual.
- Los estados de los parches (pendiente, aplicado) se actualizan dinámicamente.

## Extensibilidad

- Modularización clara permite agregar nuevos modos de parche, integraciones o mejoras de UI fácilmente.

