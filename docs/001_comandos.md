1. Apagar volomes, subir container e monitorar logs
```bash
    podman compose down -v && podman compose up -d --build && podman logs rede-dor-db -f
```
2. Listar status dos containers

```bash
    podman ps
```