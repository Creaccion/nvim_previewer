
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
