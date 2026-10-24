# Legacy configuration archive

The original container-writable searxng/settings.yml is retained as history only.
Active configs are user-owned surface-settings.yml and onion-config/settings.yml,
mounted read-only into a non-root container with separately owned writable state.
This removes the need for sudo to edit a file chowned by a running container.
The optional Tor worker is independent of surface startup and availability.
The old local searxng/ directory is ignored, not destroyed; its tracked original
is retained in Git history. Fresh clones deploy only the new read-only configs.
